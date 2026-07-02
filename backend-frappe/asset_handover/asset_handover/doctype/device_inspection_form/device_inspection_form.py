# Copyright (c) 2026, Muhammad Rafhli Alfarizi and contributors
# For license information, please see license.txt

import frappe
from frappe.model.document import Document


class DeviceInspectionForm(Document):

	def before_insert(self):
		"""
		Saat Formulir Pengecekan pertama kali dibuat:
		auto-populate tabel inspection_results dari template
		poin inspeksi milik Device Type perangkat yang dipilih.
		"""
		self.auto_populate_inspection_results()

	def auto_populate_inspection_results(self):
		if not self.device:
			return

		device = frappe.get_doc("Device", self.device)

		if not device.device_type:
			# Perangkat tidak punya jenis → tidak ada template checklist
			# Biarkan inspection_results kosong, user isi manual
			return

		device_type = frappe.get_doc("Device Type", device.device_type)

		if not device_type.inspection_points:
			return

		# Kosongkan dulu (antisipasi kalau sudah ada isian sebelumnya)
		self.inspection_results = []

		for point in device_type.inspection_points:
			self.append("inspection_results", {
				"point_name": point.point_name,
				"result": "",    # kosong, diisi oleh pemeriksa
				"notes": ""
			})
