$(document).ready(function() {
	$('#tabstrip').kendoTabStrip({
		animation:  {
			open: {
				effects: 'fadeIn'
			}
		}
	});
	
	$.ajax({
		url: baseURL + '?func=kpodictionaries.GetCurrentDictionaryData&currentDictionaryID=50010&limit=1000&page=1',
		dataType: 'json',
		success: function(result) {
			for (i = 0; i < result.DicrionaryGridData.length; i++)
				//result.DicrionaryGridData[i].text = result.DicrionaryGridData[i].Attr_Code + ' - ' + result.DicrionaryGridData[i].Attr_Description
			$('#project').kendoComboBox({
                dataTextField: 'Attr_Description',
                dataValueField: 'Attr_RecordID',
                dataSource: result.DicrionaryGridData,
                filter: 'contains',
                suggest: true
            });
		},
		error: function(result) {
			console.log(result);
		}
	});
	
	// Create date picker from input HTML element
	$("#dateFrom").kendoDatePicker({format:"dd-MM-yyyy"});
	$("#dateTo").kendoDatePicker({format:"dd-MM-yyyy"});
	
	/*var todayDate = kendo.toString(kendo.parseDate(new Date()), "dd-MM-yyyy");
	$("#dateFrom").data("kendoDatePicker").value(todayDate);
	$("#dateTo").data("kendoDatePicker").value(todayDate);*/
	
	// Create run button from button HTML element
	$('#run1').kendoButton({
		click: run1
	});
	
});

function run1(){
	if (($("#dateFrom").data("kendoDatePicker").value() == null && $("#dateTo").data("kendoDatePicker").value() != null) || ($("#dateFrom").data("kendoDatePicker").value() != null && $("#dateTo").data("kendoDatePicker").value() == null)) { 
		kendo.alert('Please specify both Dates');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	else if (!($("#dateFrom").data("kendoDatePicker").value() != null && $("#dateTo").data("kendoDatePicker").value() != null) && !($('#project').data('kendoComboBox').value() != '')) {
		kendo.alert('Please specify both Dates or Project');
		$('.k-dialog-title').html('Mandatory parameter');
		return;
	}
	
	$.ajax({
		url: baseURL + '?func=kporeports.GetDocumentFullData', 
		dataType: 'json', 
		data: {
			dateFrom: kendo.toString($('#dateFrom').data('kendoDatePicker').value(), "dd-MM-yyyy"),
			dateTo: kendo.toString($('#dateTo').data('kendoDatePicker').value(), "dd-MM-yyyy"),
			projectDictVal: $('#project').data('kendoComboBox').value()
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
					pageable: {
					    pageSize: 25
					},
					dataBound: function() {
			            for (var i = 0; i < this.columns.length; i++) {
			                this.autoFitColumn(i);
			            }
			        }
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
