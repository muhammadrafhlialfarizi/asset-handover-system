# Copyright (c) 2026, Muhammad Rafhli Alfarizi and contributors
# For license information, please see license.txt

import frappe
from frappe.model.document import Document
from frappe.utils import now_datetime, add_days


class FormAccessToken(Document):

	def before_insert(self):
		"""
		Saat token baru dibuat:
		- Generate string token acak yang aman (32 karakter hex)
		- Set waktu pembuatan
		- Set waktu kedaluwarsa default 7 hari ke depan
			(bisa di-override sebelum save jika perlu durasi berbeda)
		"""
		self.token = frappe.generate_hash(length=32)
		self.created_on = now_datetime()

		if not self.expires_on:
			# Default: token berlaku 7 hari sejak dibuat
			self.expires_on = add_days(now_datetime(), 7)
