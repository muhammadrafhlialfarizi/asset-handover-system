# Copyright (c) 2026, Muhammad Rafhli Alfarizi and contributors
# For license information, please see license.txt

import frappe
from frappe.model.document import Document


class DeviceHandoverForm(Document):

	def before_submit(self):
		"""
		Validasi sebelum Submit:
		Seluruh Perangkat Satuan dalam transaksi ini
		wajib sudah memiliki Formulir Pengecekan yang terisi (overall_result tidak kosong).
		Ini adalah kriteria sistem dari Assignment 2.
		"""
		self.validate_inspection_completeness()

	def validate_inspection_completeness(self):
		perangkat_belum_dicek = []

		for item in self.devices:
			device = frappe.get_doc("Device", item.device)

			# Hanya Perangkat Satuan yang wajib punya formulir pengecekan
			if device.category != "Satuan":
				continue

			sudah_dicek = frappe.db.exists(
				"Device Inspection Form",
				{
					"handover_form": self.name,
					"device": item.device,
					"overall_result": ["!=", ""]   # hasil sudah diisi
				}
			)

			if not sudah_dicek:
				perangkat_belum_dicek.append(
					f"- {item.device} ({device.device_name})"
				)

		if perangkat_belum_dicek:
			daftar = "\n".join(perangkat_belum_dicek)
			frappe.throw(
				f"Perangkat berikut belum memiliki Formulir Pengecekan yang terisi:\n\n"
				f"{daftar}\n\n"
				f"Selesaikan pengecekan seluruh Perangkat Satuan sebelum Submit.",
				title="Formulir Pengecekan Belum Lengkap"
			)

	def on_submit(self):
		"""
		Setelah Submit berhasil:
		Update status dan pemegang tiap perangkat sesuai jenis transaksi.
		"""
		self.update_device_status()

	def update_device_status(self):
		for item in self.devices:
			device = frappe.get_doc("Device", item.device)

			if self.transaction_type == "Penyerahan":
				device.status = "Dipegang Karyawan"
				device.current_holder = self.employee

			elif self.transaction_type == "Pengembalian":
				device.status = "Tersedia"
				device.current_holder = None

			# ignore_permissions=True karena update ini dilakukan oleh sistem,
			# bukan langsung oleh user yang mungkin tidak punya izin edit Device
			device.save(ignore_permissions=True)

	def on_cancel(self):
		"""
		Saat Cancel: kembalikan status perangkat ke kondisi sebelum transaksi.
		"""
		self.revert_device_status()

	def revert_device_status(self):
		for item in self.devices:
			device = frappe.get_doc("Device", item.device)

			if self.transaction_type == "Penyerahan":
				# Batalkan penyerahan → perangkat kembali ke gudang
				device.status = "Tersedia"
				device.current_holder = None

			elif self.transaction_type == "Pengembalian":
				# Batalkan pengembalian → perangkat kembali ke karyawan
				device.status = "Dipegang Karyawan"
				device.current_holder = self.employee

			device.save(ignore_permissions=True)
