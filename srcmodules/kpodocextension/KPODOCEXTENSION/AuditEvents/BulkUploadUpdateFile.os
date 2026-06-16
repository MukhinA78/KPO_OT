package KPODOCEXTENSION::AuditEvents

public object BulkUploadUpdateFile inherits KPODOCEXTENSION::AuditEvents::AuditEvent
	
	override boolean fEnabledToAudit = true
	override boolean fEnabledToRegister = true
	override integer fID = 1100004
	override string fDisplayName = "Bulkupload: Updated revision file"
	
end
