package KPOFIN::RESTAPIMap

public Object Fin inherits RESTIMPL::RESTAPIMap
	override boolean fEnabled = true
	
	override list fMap = {
		{ 'POST	  | api/v2/fin/DownloadDocument/{1}',					'fin|DownloadDocument|DocumentID|{1}'}, // download document
		{ 'POST	  | api/v2/fin/ParsedPDFInvoices/{1}',					'fin|ParsedPDFInvoices|sessionID|{1}'}, // return parsed invoices for bulk upload one file functionality
		{ 'POST	  | api/v2/fin/ChangeInvoiceStatus/{1}/{2}',			'fin|ChangeInvoiceStatus|PostingYear|{1}|FI|{2}'},
		{ 'POST	  | api/v2/fin/CreateLink/{1}/{2}',						'fin|CreateLink|originalNodeId|{1}|parentNodeId|{2}'},
		{ 'POST	  | api/v2/fin/ChangeInvoiceStatusTR/{1}/{2}',			'fin|ChangeInvoiceStatusTR|EmployeeID|{1}|TravelRequestId|{2}'},
		{ 'POST	  | api/v2/fin/UploadInvoiceDocument/{1}/{2}',			'fin|UploadInvoiceDocument|PostingYear|{1}|FI|{2}'},
		{ 'POST	  | api/v2/fin/UploadInvoiceDocumentByReference/{1}',	'fin|UploadInvoiceDocumentByReference|Reference|{1}'},
		{ 'POST	  | api/v2/fin/UpdateInvoiceOffset/{1}/{2}',			'fin|UpdateInvoiceOffset|PostingYear|{1}|FI|{2}'},
		{ 'POST	  | api/v2/fin/getInvoicesByVendorCode/{1}/{2}',		'fin|getInvoicesByVendorCode|InvoiceDateYear|{1}|VendorCode|{2}'},
		{ 'POST	  | api/v2/fin/SetInvoiceFI/{1}/{2}/{3}',				'fin|SetInvoiceFI|DataID|{1}|FI|{2}|PostingYear|{3}'},
		{ 'POST	  | api/v2/fin/SetInvoicePerformers/{1}/{2}',			'fin|SetInvoicePerformers|PostingYear|{1}|FI|{2}'},
		{ 'POST	  | api/v2/fin/SetInvoicePerformersTR/{1}/{2}',			'fin|SetInvoicePerformersTR|EmployeeID|{1}|TravelRequestId|{2}'},
		{ 'POST	  | api/v2/fin/UploadTravelDocument/{1}/{2}/{3}',		'fin|UploadTravelDocument|EmployeeID|{1}|TravelRequestId|{2}|DocumentType|{3}'},
		{ 'GET	  | api/v2/fin/getTravelDocuments',						'fin|getTravelDocuments'},
		{ 'POST	  | api/v2/fin/DeleteDocument',							'fin|DeleteDocument'},
		{ 'POST	  | api/v2/fin/uploadAssyncReport',						'fin|uploadAssyncReport'},
		{ 'POST	  | api/v2/fin/getNodeInfo/{1}',						'fin|getNodeInfo|NodeID|{1}'},
		{ 'GET	  | api/v2/fin/checkOffset/{1}/{2}',					'fin|checkOffset|PostingYear|{1}|FI|{2}'},
		{ 'POST	  | api/v2/fin/UploadESF/{1}',							'fin|UploadESF|esf|{1}'},
		{ 'POST	  | api/v2/fin/UploadINVR/{1}',							'fin|UploadINVR|invr|{1}'},
		{ 'GET	  | api/v2/fin/getMappingForUploadInvoice',				'fin|getMappingForUploadInvoice'}  
		}
end
