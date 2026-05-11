import json
import hmac
import hashlib
import os
import urllib3
import base64

SECRET = os.environ.get("GITHUB_SECRET", "")
BASE_URL = os.environ.get("LB_URL", "")
TARGET_URL = BASE_URL.rstrip("/") + "/events"

http = urllib3.PoolManager()


def lambda_handler(event, context):

    # -----------------------------
    # SAFE HEADERS
    # -----------------------------
    headers = event.get("headers", {}) or {}
    headers_lower = {k.lower(): v for k, v in headers.items()}

    safe_log = {
        "request_id": context.aws_request_id,
        "github_event": headers_lower.get("x-github-event"),
        "delivery_id": headers_lower.get("x-github-delivery"),
        "user_agent": headers_lower.get("user-agent"),
    }

    print("Incoming webhook:", json.dumps(safe_log))

    # -----------------------------
    # BODY HANDLING
    # -----------------------------
    body = event.get("body", "")

    if event.get("isBase64Encoded"):
        try:
            body = base64.b64decode(body).decode("utf-8")
        except Exception:
            return {
                "statusCode": 400,
                "body": json.dumps({"error": "Invalid body encoding"})
            }

    # Safe debug only (truncated)
    print("Body preview:", body[:200])

    # -----------------------------
    # SIGNATURE VALIDATION
    # -----------------------------
    signature = headers_lower.get("x-hub-signature-256")

    if not signature:
        return {
            "statusCode": 400,
            "body": json.dumps({"error": "Missing signature"})
        }

    computed = "sha256=" + hmac.new(
        SECRET.encode(),
        body.encode(),
        hashlib.sha256
    ).hexdigest()

    if not hmac.compare_digest(signature, computed):
        print("❌ Signature verification failed")
        return {
            "statusCode": 401,
            "body": json.dumps({"error": "Invalid signature"})
        }

    print("✅ Signature verified")

    # -----------------------------
    # FORWARD HEADERS (CLEANED)
    # -----------------------------
    forward_headers = {
        k: v for k, v in headers.items()
        if k.lower() not in ["host", "content-length"]
    }

    # -----------------------------
    # FORWARD REQUEST
    # -----------------------------
    try:
        response = http.request(
            "POST",
            TARGET_URL,
            body=body,
            headers=forward_headers,
            timeout=10.0
        )

        response_body = ""
        try:
            response_body = response.data.decode("utf-8")
        except Exception:
            response_body = "<non-decodable>"

        print("Forward status:", response.status)

        # -----------------------------
        # PROPAGATE STATUS CODE
        # -----------------------------
        if 200 <= response.status < 300:
            return {
                "statusCode": 200,
                "body": json.dumps({
                    "message": "Webhook processed successfully",
                    "github_event": headers_lower.get("x-github-event"),
                    "delivery_id": headers_lower.get("x-github-delivery"),
                    "upstream_status": response.status
                })
            }

        else:
            print("⚠️ Upstream error:", response.status)

            return {
                "statusCode": response.status,
                "body": json.dumps({
                    "message": "Upstream service failed",
                    "upstream_status": response.status,
                    "upstream_response": response_body
                })
            }

    except Exception as e:
        print("❌ Forwarding error:", str(e))

        return {
            "statusCode": 502,
            "body": json.dumps({
                "message": "Bad Gateway - forwarding failed",
                "error": str(e)
            })
        }