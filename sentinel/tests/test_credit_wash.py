"""
Offline tests: a credit car settled on account (signed coupon) brings in no cash and no
digital money, so Sentinel never counts it in a desk's drawer (same rule as the app).
"""

import json
import unittest

from sentinel.core import app_meta


def _booking(meta: dict, method="cash", amount=600):
    return {
        "is_paid": True,
        "payment_method": method,
        "total_amount": amount,
        "delivery_location": app_meta.BOOKING_META_PREFIX + json.dumps(meta) + "]",
    }


class CreditWashTests(unittest.TestCase):
    def test_on_account_car_is_neither_cash_nor_digital(self):
        b = _booking({"crId": "CRC-1", "crName": "Bishoftu Town Office", "onAcct": True, "coupon": "0007"})
        self.assertEqual(app_meta.cash_and_digital(b), (0.0, 0.0))

    def test_normal_cash_car_still_counts_as_cash(self):
        b = _booking({"collectedByRole": "cashier"})
        self.assertEqual(app_meta.cash_and_digital(b), (600.0, 0.0))

    def test_credit_car_not_yet_settled_is_not_special(self):
        # Booked for an institution but not settled on account: the normal rule applies.
        b = _booking({"crId": "CRC-1"}, method="telebirr")
        self.assertEqual(app_meta.cash_and_digital(b), (0.0, 600.0))


if __name__ == "__main__":
    unittest.main()
