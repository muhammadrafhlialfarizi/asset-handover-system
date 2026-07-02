# Copyright (c) 2026, Muhammad Rafhli Alfarizi and contributors
# For license information, please see license.txt

import frappe
from frappe.model.document import Document


class Device(Document):

	def validate(self):
		self.validate_category_fields()

	def validate_category_fields(self):
		"""
		Aturan bisnis berdasarkan kategori perangkat:
		- Satuan  : wajib punya Nomor Inventaris yang unik
		- Gabungan: wajib punya Jumlah Stok minimal 1,
								Nomor Inventaris mewakili satu kelompok (tidak harus unik per unit)
		"""
		if self.category == "Satuan":
			if not self.inventory_no:
				frappe.throw(
					"Perangkat <b>Satuan</b> wajib memiliki Nomor Inventaris.",
					title="Validasi Gagal"
				)

			# Cek keunikan inventory_no — tidak boleh dipakai perangkat Satuan lain
			duplikat = frappe.db.get_value(
				"Device",
				{
					"inventory_no": self.inventory_no,
					"category": "Satuan",
					"name": ["!=", self.name]   # kecualikan dirinya sendiri saat edit
				},
				"name"
			)
			if duplikat:
				frappe.throw(
					f"Nomor Inventaris <b>{self.inventory_no}</b> sudah digunakan "
					f"oleh perangkat lain ({duplikat}). Gunakan nomor yang berbeda.",
					title="Nomor Inventaris Duplikat"
				)

		elif self.category == "Gabungan":
			if not self.quantity or self.quantity < 1:
				frappe.throw(
					"Perangkat <b>Gabungan</b> wajib memiliki Jumlah Stok minimal 1.",
					title="Validasi Gagal"
				)
