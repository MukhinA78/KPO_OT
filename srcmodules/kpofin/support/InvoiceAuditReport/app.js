var ReportApp = ( function() {
	// constructor
	return {
		ReportApp: function ( params ){
			var self = this;
			
			var content = {
				browseFolder : function( foldername, selectableType ) {
						var windowWidth = 800,
							windowHeight = 600,
							dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
							dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
							screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
							screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
							leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
							toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
						var wPopUpWindow = window.open(self.urlPrefix + "?func=ll&objAction=targetBrowse" + 
								"&headerLabel=SelectFolder" +
								"&formname=invForm" + 
								"&fieldprefix=" + foldername + 
								"&selectScreen={" + selectableType + "}" , //node subtypes, folders only
								"SelectWidget",
								'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				},
				clearAllFilters:function() {
					var md_contained_values = $( "input[class='m_combobox_attr']" );
					$.each( md_contained_values, function( i, el ) {
						var _el = $(el).data("kendoComboBox");
						_el.value('');
					} );
					
					var d_contained_values = $( "input[class='combobox_attr']" );
					$.each( d_contained_values, function( i, el ) {
						var _el = $(el).data("kendoComboBox");
						_el.value('');
					} )
					
					var ug_contained_values = $( "input[class='ug_combobox_attr']" );
					$.each( ug_contained_values, function( i, el ) {
						var _el = $(el).data("kendoComboBox");
						_el.value('');
					} );
					// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
					var date_values = $( "div.date_attr" );
					$.each( date_values, function( i, el ) {
						var inputs = $(el).find("input[data-role='dateinput']");
						$.each( inputs, function( i, inp ) {
							var _inp = $(inp).data("kendoDateInput");
							_inp.value('');
							_inp.trigger("change");
						} )
					} );
					
					var text_values = $( "input[class='k-textbox text_attr']" );
					$.each( text_values, function( i, el ) {
						$(el).val( null );
					} );
					
					var int_popup_values = $( "input[class='intpopup_attr']" );
					$.each( int_popup_values, function( i, el ) {
						var _el = $(el).data("kendoComboBox");
						_el.value('');
					} )
				},
				run : function() {
					var rData = {}, attrValue;
					
					rData.location = {"type":"location","value": $("#location_ID").val()};
					
					var m_comboboxes = $("div[class='m_combobox_attr_container']").each( function ( i, el ) {
						var m_contained_values = $( el ).find( "input[class='m_combobox_attr']" );
						$.each( m_contained_values, function( ii, i_el ) {
							
							var tableName	= $( i_el ).attr("dicttablename"),
								pk			= $( i_el ).attr("currentprimarykey"),
								dictid		= $( i_el ).attr("dictid"),
								catid		= $( i_el ).attr("catid"),
								attrid		= $( i_el ).attr("attrid");
							attrValue = $( i_el ).data( "kendoComboBox" ).value();
							if (typeof attrValue !== 'undefined' && attrValue != '') {
								if( !rData[ $(this).attr("attrid") ] ){
									rData[ $(this).attr("attrid") ] = {
												"type":"mdict",
												"values":[attrValue],
												"data":{ "tableName": tableName,
														 "pk":pk,
														 "catid":catid,
														 "attrid":attrid,
														 "dictid":dictid }
									};
								} else {
									rData[ $(this).attr("attrid") ].values.push(attrValue)
								}
							}
						} )
					});
					
					var comboboxes = $("input[class='combobox_attr']").each( function ( i, el ){
						attrValue = $(this).data("kendoComboBox").value();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							if( !rData[ $(this).attr("attrid") ] ) {
								rData[ $(this).attr("attrid") ] = {"type":"dict","values":[attrValue]};
							} else {
								rData[ $(this).attr("attrid") ].values.push(attrValue)
							}
						}
					});
					
					var ug_comboboxes = $("input[class='ug_combobox_attr']").each( function ( i, el ){
						attrValue = $(this).data("kendoComboBox").value();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							if( !rData[ $(this).attr("attrid") ] ) {
								rData[ $(this).attr("attrid") ] = {"type":"ug","values":[attrValue]};
							} else {
								rData[ $(this).attr("attrid") ].values.push(attrValue)
							}
						}
					});
					
					var intPopups = $("input[class='intpopup_attr']").each( function ( i, el ){
						
						attrValue = $(this).data("kendoComboBox").value();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							if( !rData[ $(this).attr("attrid") ] ) {
								rData[ $(this).attr("attrid") ] = {"type":"intpopup","values":[attrValue]};
							} else {
								rData[ $(this).attr("attrid") ].values.push(attrValue);
							}
						}
					});
					
					$.each( self.DateAttrs, function( i, el ){
						
						var datePickerFromPicker = $( "#date_from_" + el.ID ).data( "kendoDateTimePicker" );
						var datePickerToPicker = $( "#date_to_" + el.ID ).data( "kendoDateTimePicker" );
						
						var dateFrom = datePickerFromPicker.value();
						var dateTo = datePickerToPicker.value();
						
						if (	typeof dateFrom !== 'undefined' && dateFrom !== null && dateFrom != '' &&
								typeof dateTo !== 'undefined' && dateTo !== null && dateTo != '' ){
							rData[el.ID] = {
								"type" : "date",
								"start" : moment( dateFrom ).format('YYYY-MM-DD HH:mm'),
								"end" : moment( dateTo ).format('YYYY-MM-DD HH:mm')
							};
						}
						
					});
					
					$.each(self.TextAttrValues, function( i,elem ){
						
						if( !rData[ elem.Attr.ID ] ) {
							rData[ elem.Attr.ID ] = {"type": "text", "values": [elem.Value]};
						} else {
							rData[ elem.Attr.ID ].values.push(elem.Value)
						}
					});
					
					$('#data').empty();
					$('#data').removeClass();
					
					$("div[class='txt_attr_container']").each( function ( i, el ) {
						var t_contained_values = $( el ).find( "input[class='k-textbox text_attr']" );
						$.each( t_contained_values, function( ii, i_el ){
							var attrid		= $( i_el ).attr("attrid");
							var attrValue = $( "#" + i_el.id ).val();
							if ( typeof attrValue !== 'undefined' && attrValue != '' ) {
								if( rData[attrid] && rData[attrid].values.length > 0 ) {
									rData[attrid].values.push(attrValue)
								} else {
									rData[attrid] = {
										"type" : "text",
										"values" : [ attrValue ]
									};
								}
							}
						});
					});
					console.log( rData )
					kendo.ui.progress( $('#data'), true );
					$.ajax({
						url: self.urlPrefix + '?func=kpofin.InvoiceAuditReportGetData',
						dataType: 'json',
						data: {
							//nodeLocation: self.nodeLocation,
							rData: JSON.stringify(rData)
							//attrs: JSON.stringify(self.attrs)
						},
						success: function(result) {
							if ( result.ok ){
								kendo.ui.progress($('#data'), false);
								if ( result.data.length == 0 ) {
									$('#data').html('<div class="no-records">' +
										'<h2>No data found for your query.</h2>' +
									'</div>')
								} else {
									
									$('#data').kendoGrid({
										toolbar: [	"excel",
													{template: 	'<input style="vertical-align:middle;" type="checkbox" id="excelExportAll" checked="true">' + 
																'<label for="excelExportAll" title="If unchecked, only the current page is exported">Export all pages</label>'}],
										excel: {
											allPages: true
										},
										excelExport: function(e) {
											e.preventDefault();
											var workbook = e.workbook;
											var sheet = workbook.sheets[0];
											var urlPrefix = window.location.protocol + "//" + window.location.host;
											
											for (var i = 1; i < sheet.rows.length; i++) {
												var row = sheet.rows[i];
												// we create a formula hyperlink
												//row.cells[0].formula = '=HYPERLINK("' + urlPrefix + row.cells[0].value + '","open")';
												// We set the color property as blue, underlined and right aligned to make it look like a link
												///row.cells[0].format = '[Blue]';
												//row.cells[0].underline = true;
												//row.cells[0].textAlign = 'right';
												for (var cellIndex = 0; cellIndex < row.cells.length; cellIndex ++) {
													var cell = row.cells[cellIndex];
													if(cell.value && cell.value.toString().indexOf("<br/>") >= 0){
														cell.value = cell.value.replaceAll("<br/>", "\n");
														cell.value = cell.value.replaceAll("<strong>", "");
														cell.value = cell.value.replaceAll("</strong>", "");
														cell.value = cell.value.replaceAll("<span class='LastDateDiff'>", "");
														cell.value = cell.value.replaceAll("</span>", "");
														cell.wrap = true;
														console.log("row: " + i + " col: " + cellIndex)
														console.log(cell.colSpan);
														console.log(cell.rowSpan);
														var newRow = {
																cells: [
																	{
																		value: cell.value.split("\n")[1].split("target='_blank'>")[1].split("</a>")[0], // select only link value
																		background: cell.background,
																		colSpan: 7,
																		color: cell.color
																		//formula: '=HYPERLINK("' + urlPrefix + cell.value + '","open")',
																		//format: '[Blue]',
																		//underline: true
																
																	}
																]
															};
														[].splice.apply(sheet.rows, [i + 1, 0].concat([newRow]));
														
														cell.value = cell.value.split("\n")[0]; //cut link part
													}
													if (cellIndex == 3 || cellIndex == 5) {// dates
														cell.format = "dd/MM/yyyy HH:mm"
													}
													if (cellIndex == 4 || cellIndex == 6) { // date diffs
														cell.format = "##0.00"
													}
												}
											}
											
											kendo.saveAs({
												dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
												fileName: "Invoice Audit Report " + self.formatDate(new Date()) + ".xlsx"
											});
										},
										dataSource: {
											group: {field: "DataID",
												aggregates: [
													{ field: "NodeName", aggregate: "min" }, 
													{ field: "FI", aggregate: "min" },
													{ field: "PostingYear", aggregate: "min" }, 
													{ field: "CompanyName", aggregate: "min" },
													{ field: "EventDate", aggregate: "max"},
													{ field: "DueDate", aggregate: "max"},
													{ field: "LocationPath", aggregate: "min"},
													{ field: "ParentID", aggregate: "min"}
													]
										},
											
										data: result.data,
										pageSize: 50//,
										//sort: {field: "A_19", dir: "asc"},
										},
										sortable: {
											mode: "single",
											allowUnsort: true
										},
										pageable: true,
										resizable: true,
										dataBound: function() {
											/*
											var columsSumWidth = 0
											for (var i = 0; i < this.columns.length - 1; i++) {
												this.autoFitColumn(i);
												columsSumWidth += this.thead.closest("table").children("colgroup").find("col").eq(i).width();
											}
											var tableWidth = this.tbody.closest("table").width();
											var minColumnWidth = 200;
											
											var lastThead = this.thead.closest("table").children("colgroup").find("col").eq(this.columns.length - 1);
											var lastTbody = this.tbody.closest("table").children("colgroup").find("col").eq(this.columns.length - 1); 
											if (tableWidth - columsSumWidth < minColumnWidth){
												lastThead.width(minColumnWidth);
												lastTbody.width(minColumnWidth);
											}
											*/
											var grid = this;
											grid.table.find("tr").each(function () {
												var dataItem = grid.dataItem(this);
												$(this).css("color", self.getThemeColor(dataItem.DateDiff1));
												$(this).find(".DateDiff2Template").each (function(){
													$(this).css("color", self.getThemeColor(-dataItem.DateDiff2 + 3));
												});
												kendo.bind($(this), dataItem);
											});
											grid.table.find(".LastDateDiff2").each(function () {
												$(this).css("color", self.getThemeColor($(this).text()));
											});
										},
										columns: [{
											field: "DataID",
											title: "DataID",
											groupHeaderTemplate: "CompanyName: <strong>#=aggregates.CompanyName.min#</strong>, " +
													"Posting Year: <strong>#=aggregates.PostingYear.min#</strong>, " +
													"FI: <strong>#=aggregates.FI.min#</strong>, " +
													"Due Date: <strong>#=kendo.format('{0:dd/MM/yyyy HH:mm}', aggregates.DueDate.max)#</strong>, " + 
													"Last Status date diff: <span class='LastDateDiff'> #= ((new Date() - aggregates.EventDate.max) / (24*60*60*1000)).toFixed(2)#</span>" +
													"<br/><a href='" + self.urlPrefix + "?func=ll&objId=#= aggregates.ParentID.min #&objAction=browse&viewType=1' target='_blank'>#=aggregates.LocationPath.min#</a>",
											hidden: true
										},
										{
											field: "UserFullName",
											title: "User"
										},
										{
											field: "Status",
											title: "Status"
										},
										{
											field: "DueDate",
											title: "Due Date",
											type: "date",
											format: "{0:dd/MM/yyyy HH:mm}"
										},
										{
											field: "DateDiff1",
											title: "Date diff between Due Date and Event Date",
											template: "<span class='DateDiffTemplate'>#=kendo.format('{0:n2}', DateDiff1)#</span>"
										},
										{
											field: "EventDate",
											title: "Event Date",
											type: "date",
											format: "{0:dd/MM/yyyy HH:mm}"
										},
										{
											field: "DateDiff2",
											title: "Date diff between Event Dates",
											template: "<span class='DateDiff2Template'>#=kendo.format('{0:n2}', DateDiff2)#</span>"
										}]
									});
									
								};
								
								$("#excelExportAll").on("change", function(e) {
									$('#data').data("kendoGrid").options.excel.allPages = $(this).is(':checked');
								});
								
							}
							else {
								kendo.ui.progress($('#data'), false);
								var errorMessage = $("#errorMessage");
								errorMessage.kendoDialog({
									width: "400px",
									title: "Error message from Content Server",
									closable: true,
									modal: true,
									content: "<p>"+result.errMsg+"<p>"
								});
								errorMessage.data("kendoDialog").open();
							}
						},
						error: function(result) {
							kendo.ui.progress($('#data'), false);
							var errorMessage = $("#errorMessage");
							errorMessage.kendoDialog({
								width: "400px",
								title: result.statusText,
								closable: true,
								modal: true,
								content: result.responseText
							});
							errorMessage.data("kendoDialog").open();
						}
					});
				},
				formatDate: function(date) {
					if(date === null){
						return null;
					}
					
					var day = date.getDate();
					var month = date.getMonth() + 1;
					var year = date.getFullYear();
					if (day < 10) {
						day = "0" + day;
					}
					if (month < 10) {
						month = "0" + month;
					}
					var d = year + month.toString() + day;
					return d
				},
				getThemeColor: function(dateDiff) {
					var themeColor = ''
					
					if (dateDiff < -10){
						themeColor = '#fc0303';
					} else if (dateDiff < -7){
						themeColor = '#e51717';
					} else if (dateDiff < -5){
						themeColor = '#cc2929';
					} else if (dateDiff < -3){
						themeColor = '#b33636';
					} else if (dateDiff < -1){
						themeColor = '#993d3d';
					} else if (dateDiff < 0){
						themeColor = '#7f4040';
					}
					return themeColor;
				},
				delMDictRow: function( e ) {
					var el = e.event.target,
						attrid = $(el).attr("attrid"),
						containerid = $(el).attr("containerid"),
						ordernumber = $(el).attr("ordernumber");
					$("#delcont_" + attrid + "_" + ordernumber ).remove();
					$("#br_" + attrid + "_" + ordernumber ).remove();
				},
				delTxtRow: function( e ) {
					var el = e.event.target,
					attrid = $(el).attr("attrid"),
					containerid = $(el).attr( "containerid" ),
					ordernumber = $(el).attr( "ordernumber" );
					$( "#delcont_" + attrid + "_" + ordernumber ).remove();
					$( "#br_" + attrid + "_" + ordernumber ).remove();
				},
				getRandomIntInclusive: function(min, max) {
					min = Math.ceil(min);
					max = Math.floor(max);
					return Math.floor(Math.random() * (max - min + 1)) + min;
				},
				addTextRow: function( e ) {
					var el = e.event.target,
					attrid = $(el).attr( "attrid" ),
					containerid = $(el).attr( "containerid" ),
					attrdisplayname = $(el).attr( "attrdisplayname" ),
					randomId = self.getRandomIntInclusive( 1000, 9999 );
					
					var rowTemplate = 	"<br id = 'br_" + attrid + "_" + randomId + "' > " + 
					"<div id = 'delcont_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
							"<input 	id = 'text_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"class = 'k-textbox text_attr' " +
										"placeholder = '" + attrdisplayname + "...' " +
										"style = 'width: 230px;' /> " +
							"<button id='delButton_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"ordernumber = '" + randomId + "' " +
										"containerid = 'txtAttrContainer_" + attrid + "' " +
										"class = 'k-button mdictAddButton' " +
										"title='Remove filter value'>-</button> " +
					"</div>"
					
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + attrid + '_' + randomId).kendoButton({
						click: self.delTxtRow
					});
				},
				addUserOfGroupRow: function( e ) {
					var el = e.event.target,
					attrid = $(el).attr( "attrid" ),
					containerid = $(el).attr( "containerid" ),
					attrdisplayname = $(el).attr("attrdisplayname"),
					selectGroup = $(el).attr("selectGroup"),
					//countExist = $("#" +containerid).find(".delcont").length;
					randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_" + attrid + "_" + randomId + "' > " + 
					"<div id = 'delcont_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
							"<input 	id = 'userOfGroup_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"class = 'ug_combobox_attr' " +
										"placeholder = 'Select " + attrdisplayname + "...' " +
										"style = 'width: 230px;' /> " +
							"<button id='delButton_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"selectGroup = '" + selectGroup + "' " +
										"ordernumber = '" + randomId + "' " +
										"containerid = 'userOfGroupContainer_" + attrid + "' " +
										"class = 'k-button mdictAddButton' " +
										"title='Remove filter value'>-</button> " +
					"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					self.setUserOfGroupKendoCombobox( attrid + "_"+ randomId , el, selectGroup );
				},
				addDictRow: function( e ){
					var el = e.event.target,
					attrid = $(el).attr("attrid"),
					containerid = $(el).attr("containerid"),
					attrdisplayname = $(el).attr("attrdisplayname"),
					dictid = $(el).attr("dictid"),
					dictionaryTableName = $(el).attr("dicttablename"),
					currentprimarykey = $(el).attr("currentprimarykey"),
					//countExist = $("#" +containerid).find(".delcont").length;
					randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_" + attrid + "_" + randomId + "' > " + 
							"<div id = 'delcont_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
									"<input 	id = 'dict_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"class = 'combobox_attr' " +
												"placeholder = 'Select " + attrdisplayname + "...' " +
												"style = 'width: 230px;' /> " +
									"<button id='delButton_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"ordernumber = '" + randomId + "' " +
												"containerid = 'dictContainer_" + attrid + "' " +
												"class = 'k-button mdictAddButton' " +
												"title='Remove filter value'>-</button> " +
							"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					
					self.setDictKendoCombobox(	attrid, 
										"_" + randomId, 
										{ 
											DictionaryID:dictid,
											DictionaryTableName:dictionaryTableName,
											CurrentPrimaryKey:currentprimarykey
										} )
				},
				addMDictRow: function( e ) {
					var el = e.event.target,
						attrid = $(el).attr("attrid"),
						containerid = $(el).attr("containerid"),
						attrdisplayname = $(el).attr("attrdisplayname"),
						dictid = $(el).attr("dictid"),
						dictionaryTableName = $(el).attr("dicttablename"),
						currentprimarykey = $(el).attr("currentprimarykey"),
						//countExist = $("#" +containerid).find(".delcont").length;
						randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_" + attrid + "_" + randomId + "' > " + 
							"<div id = 'delcont_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
									"<input 	id = 'dict_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"class = 'm_combobox_attr' " +
												"placeholder = 'Select " + attrdisplayname + "...' " +
												"style = 'width: 230px;' /> " +
									"<button id='delButton_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"ordernumber = '" + randomId + "' " +
												"containerid = 'dictContainer_" + attrid + "' " +
												"class = 'k-button mdictAddButton' " +
												"title='Remove filter value'>-</button> " +
							"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					
					self.setDictKendoCombobox(	attrid, 
										"_" + randomId, 
										{ 
											DictionaryID:dictid,
											DictionaryTableName:dictionaryTableName,
											CurrentPrimaryKey:currentprimarykey
										} )
				},
				setUserOfGroupKendoCombobox: function( id, el, sg ){
					var combo = $("#userOfGroup_" + id).kendoComboBox({
						dataTextField: 'text',
						dataValueField: 'id',
						autoBind: false,
						//dataSource: dataSource,
						filter: 'contains',
						clearButton: true,
						filtering: function( e ) {
							var filter = e.filter;
							if (filter && !filter.value) {
								//prevent filtering if the filter does not value
								e.preventDefault();
							}
							this.dataSource.transport.filterValue = e.filter.value;
						},
						minLength: 1
					});
					var dataSource = new kendo.data.DataSource({
						dataType: 'json',
						serverFiltering: true,
						transport: {
							selectGroup:el.SelectGroup,
							comboID: "#userOfGroup_" + id,
							urlPrefix: this.urlPrefix,
							read: function (options) {
								$.ajax({
									type:'POST',
									dataType: 'json',
									url: this.urlPrefix,
									data: {
										func: 'pawdattributes.getDataForAttrUserOfGroup',
										group:( this.selectGroup ) ? this.selectGroup : sg,
										query:this.filterValue,
										page:1,
										start:0,
										limit:25
									},
									success: function(result) {
										options.success( ( result.data ) ? result.data : [] );
									},
									error: function(result) {
										options.error(result);
									}
								});
							}
						}
					});
					
					$("#userOfGroup_" + id ).data("kendoComboBox").setDataSource(dataSource);
					if( el.Type == 614 ){
						$("#addButton_" + id + "_0" ).kendoButton({
							click: this.addUserOfGroupRow
						});
					}
				},
				setDictKendoCombobox: function( id, postfix, el ) {
					var combo = $("#dict_" + id + postfix).kendoComboBox({
						dataTextField: 'name',
						dataValueField: 'id',
						autoBind: false,
						//dataSource: dataSource,
						filter: 'contains',
						clearButton: true,
						filtering: function(e) {
							var filter = e.filter;
							if (filter && !filter.value) {
								//prevent filtering if the filter does not value
								e.preventDefault();
							}
							this.dataSource.transport.filterValue = e.filter.value;
						},
						minLength: 1
					});
					var dataSource = new kendo.data.DataSource({
						dataType: 'json',
						serverFiltering: true,
						transport: {
							currentDictionaryID:el.DictionaryID,
							dictionaryTableName:el.DictionaryTableName,
							currentPrimaryKey:el.CurrentPrimaryKey,
							comboID: "#dict_" + id + postfix,
							urlPrefix: this.urlPrefix,
							read: function (options) {
								$.ajax({
									type:'POST',
									dataType: 'json',
									url: this.urlPrefix,
									data: {
										func: 'kpodictionaries.getLiveSearchDataForAttribute',
										currentDictionaryID:this.currentDictionaryID,
										DictionaryTableName:this.dictionaryTableName,
										CurrentPrimaryKey:this.currentPrimaryKey,
										query:this.filterValue,
										isReport: 1,
										page:1,
										start:0,
										limit:25
									},
									success: function(result) {
										options.success(result.data);
									},
									error: function(result) {
										options.error(result);
									}
								});
							}
						}
					});
					
					$("#dict_" + id + postfix).data("kendoComboBox").setDataSource(dataSource);
					if( el.Type == 620 ){
						$("#addButton_" + id + postfix ).kendoButton({
							click: this.addMDictRow
						});
					}
					if( el.Type == 600 ){
						$("#addButton_" + id + "_0" ).kendoButton({
							click: this.addDictRow
						});
					}
				},
				init: function(){
					
					$.each( this.TextAttrs, function( i, el ) {
						$("#addButton_" + el.ID + "_0" ).kendoButton({
							click: self.addTextRow
						});
					});
					
					$.each(this.DictionaryAttrs, function(i,el){
						var dataTextField, idPostfix = '';
						if(el.Type == 620 ){
							idPostfix = '_0';
						}
						self.setDictKendoCombobox( el.ID, idPostfix, el );
					});
					
					kendo.culture().calendar.firstDay = 1; //set Monday as first day of week
					$.each(this.DateAttrs, function(i,elem){
						var from_dtp = $("#date_from_" + elem.ID).kendoDateTimePicker({
							format: "dd/MM/yyyy HH:mm",
							timeFormat: "HH:mm",
							interval: 30,
							//labels: false,
							dateInput: true
						}).data("kendoDateTimePicker");
						var clearFromButton = '<span class="k-link k-link-clear" title="Clear date range" aria-label="Clear the DateTimePicker"><span unselectable="on" class="k-icon k-i-close" aria-controls="date_'+ elem.ID + '"></span></span>';
						from_dtp.wrapper.find(".k-select").append(clearFromButton);
						//
						var to_dtp = $("#date_to_" + elem.ID).kendoDateTimePicker({
							format: "dd/MM/yyyy HH:mm",
							timeFormat: "HH:mm",
							//labels: false,
							interval: 30,
							dateInput: true
						}).data("kendoDateTimePicker");
						var clearToButton = '<span class="k-link k-link-clear" title="Clear date range" aria-label="Clear the DateTimePicker"><span unselectable="on" class="k-icon k-i-close" aria-controls="date_'+ elem.ID + '"></span></span>';
						to_dtp.wrapper.find(".k-select").append(clearToButton);
						
					});
					
					$.each(this.IntPopupAttrs, function( i, elem ){
						$("#intpopup_" + elem.ID).kendoComboBox({
							dataSource: elem.ValidValues
						});
					});
					
					$.each(this.UserOfGroupAttrs, function( i, el ){
						self.setUserOfGroupKendoCombobox( el.ID, el );
					});
					
					$(".k-link.k-link-clear").on("click", function(e) {
						var dtp = $(e.target).closest(".k-datetimepicker").find("input[data-role='datetimepicker']").data("kendoDateTimePicker");
						var di = $(e.target).closest(".k-datetimepicker").find("input[data-role='datetimepicker']").data("kendoDateInput");
						
						dtp.value(null);
						dtp.trigger("change");
						
						di.value(null);
						di.trigger("change");
					} );
					
					$('#run').kendoButton({
						click: this.run
					});
					$('#clearAllFilters').kendoButton({
						click: this.clearAllFilters
					});
					
					$( document ).keypress( function( event ) {
						var keycode = (event.keyCode ? event.keyCode : event.which);
						if(keycode == '13'){
							self.run();
						}
					});
				}
			}
			$.extend(true, this, params, content);
			this.init();
		}
	}.ReportApp
} )();