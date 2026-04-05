import json
from urllib.error import HTTPError
from urllib.request import urlopen


def fetch_json(path):
    with urlopen(f"http://localhost:8080/{path}") as response:
        assert response.headers.get_content_type() == "application/json"
        return json.load(response)


def fetch_http_error(path):
    try:
        fetch_json(path)
    except HTTPError as exc:
        assert exc.headers.get_content_type() == "application/json"
        return exc.code, json.load(exc)
    raise AssertionError("expected HTTPError")


def test_profile_json():
    data = fetch_json("mobile_test/json")
    assert data["user"]["username"] == "mobile_test"
    assert "tweets" in data
    assert isinstance(data["tweets"]["content"], list)


def test_status_json():
    data = fetch_json("jack/status/20/json")
    assert data["tweet"]["id"] == "20"
    assert data["tweet"]["user"]["username"] == "jack"
    assert "replies" in data


def test_search_json():
    data = fetch_json("search/json?f=tweets&q=from%3Amobile_test")
    assert data["query"]["kind"] == "tweets"
    assert isinstance(data["content"], list)


def test_invalid_status_json():
    code, data = fetch_http_error("mobile_test/status/120938109238/json")
    assert code == 404
    assert data["error"] == "Tweet not found"
