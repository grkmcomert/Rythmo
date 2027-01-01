import unittest
from unittest.mock import patch

import restore_shots as shots


class RestoreTest(unittest.TestCase):
    def test_resume_unfinished_upload(self):
        expected = shots.manifest("he", "ipad_*.jpg")
        rows = [{"id": name, "attributes": {"fileName": name, "sourceFileChecksum": digest,
                 "assetDeliveryState": {"state": "COMPLETE"}}} for name, digest in expected.items()]
        f = shots.shot_files("he", "ipad_*.jpg")[7]
        pending = {"id": "pending", "attributes": {"fileName": f.name, "fileSize": f.stat().st_size,
                   "assetDeliveryState": {"state": "AWAITING_UPLOAD"}, "uploadOperations": [{}]}}
        with patch.object(shots, "get_all", side_effect=[rows[:7] + [pending] + rows[8:], rows]), \
             patch.object(shots, "upload_shot") as upload, patch.object(shots, "call", return_value={"data": pending}) as api:
            shots.restore_set("lid", "APP_IPAD_PRO_3GEN_129", "sid", "he", "ipad_*.jpg", expected)
            upload.assert_called_once_with("sid", f, pending)
            api.assert_called_once_with("GET", "/v1/appScreenshots/pending")

    def test_partial_set(self):
        expected = shots.manifest("tr", "[0-9]*.jpg")
        rows = [{"id": name, "attributes": {"fileName": name, "sourceFileChecksum": digest,
                 "assetDeliveryState": {"state": "COMPLETE"}}} for name, digest in expected.items()]
        with patch.object(shots, "get_all", side_effect=[rows[:-1], rows]), \
             patch.object(shots, "upload_shot") as upload, patch.object(shots, "call") as api:
            shots.restore_set("lid", "APP_IPHONE_67", "sid", "tr", "[0-9]*.jpg", expected)
            upload.assert_called_once()
            self.assertEqual(upload.call_args.args[1].name, "10.jpg")
            api.assert_not_called()
        rows[0]["attributes"]["sourceFileChecksum"] = "different"
        with self.assertRaises(ValueError):
            shots.check_remote(rows, expected)


if __name__ == "__main__":
    unittest.main()
