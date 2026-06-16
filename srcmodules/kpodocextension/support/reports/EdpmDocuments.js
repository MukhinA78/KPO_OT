$(document).ready(function() {
	$('#tabstrip').kendoTabStrip({
		animation:  {
			open: {
				effects: 'fadeIn'
			}
		}
	});
	
	// Create date picker from input HTML element
	$("#dateFrom").kendoDatePicker({format:"dd-MM-yyyy"});
	$("#dateTo").kendoDatePicker({format:"dd-MM-yyyy"});
	
	var todayDate = kendo.toString(kendo.parseDate(new Date()), "dd-MM-yyyy");
	$("#dateFrom").data("kendoDatePicker").value(todayDate);
	$("#dateTo").data("kendoDatePicker").value(todayDate);
	
	// Create run button from button HTML element
	$('#run1').kendoButton({
		click: run1
	});
	
});

function run1(){
	$.ajax({
		url: baseURL + '?func=kporeports.GetDocumentAttrsData', 
		dataType: 'json', 
		data: {
			dateFrom: kendo.toString($('#dateFrom').data('kendoDatePicker').value(), "dd-MM-yyyy"),
			dateTo: kendo.toString($('#dateTo').data('kendoDatePicker').value(), "dd-MM-yyyy")
		},
		success: function(result) {
			if (result.ok){
				$('#data1').kendoGrid({
					toolbar: ["excel"],
					excelExport: function(e) {
						e.preventDefault();
						var workbook = e.workbook;
						kendo.saveAs({
							dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
							fileName: "SUPPLIER AND VENDOR DOCUMENTS.xlsx"
						});
					},
					dataSource: {
						data: result.data
					},
					columns: [{
						field: "document_number",
						title: "Document Number"
					},{
						field: "po_number",
						title: "PO Number"
					},{
						field: "po_company_name",
						title: "PO & Company Name"
					},{
						field: "criticality",
						title: "Criticality"
					},{
						field: "document_description",
						title: "Document Description"
					},{
						field: "revision_number",
						title: "Revision Number"
					},{
						field: "internal_approval_code",
						title: "Internal Approval Code"
					},{
						field: "internal_approval_description",
						title: "Internal Approval Code Description"
					},{
						field: "vendor_name",
						title: "Vendor Name"
					}]
				});
			}
			else {
				console.log(result)
			}
		},
		error: function(result) {
			console.log(result);
		}
	});
	
}
