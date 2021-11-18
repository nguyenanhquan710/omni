import hmac
import time
import hashlib


def get_timestamp():
    timestamp = int(time.time())
    return timestamp


def get_signature(endpoint, path, request_data, partner_key):
    base_string = endpoint + path + "|" + request_data
    key_bytes = bytes(partner_key, 'latin-1')
    data_bytes = bytes(base_string, 'latin-1')
    sign = hmac.new(key_bytes, data_bytes, hashlib.sha256).hexdigest()
    return sign
