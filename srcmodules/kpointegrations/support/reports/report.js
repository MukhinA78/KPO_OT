var ReportApp = ( function() {
	// constructor
	return {
		ReportApp: function ( params ){
			var self = this;
			
			var content = {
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
				buildClientGrid2 : function( result ) {
					console.log( result )
					if ( result.ok ) {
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
										row.cells[0].formula = '=HYPERLINK("' + urlPrefix + row.cells[0].value + '","open")';
										// We set the color property as blue, underlined and right aligned to make it look like a link
										row.cells[0].format = '[Blue]';
										row.cells[0].underline = true;
										row.cells[0].textAlign = 'right';
										for (var cellIndex = 0; cellIndex < row.cells.length; cellIndex ++) {
											var cell = row.cells[cellIndex];
											if(cell.value && cell.value.toString().indexOf("<br/>") >= 0){
												cell.value = cell.value.replace("<br/>", "\n");
												cell.wrap = true;
											}
										}
									}
									
									kendo.saveAs({
										dataURI: new kendo.ooxml.Workbook(workbook).toDataURL(),
										fileName: "Report - " + self.categoryName + " " + self.formatDate(new Date()) + ".xlsx"
									});
								},
								dataSource: {
									data: result.data,
									pageSize: 20
								},
								sortable: {
									mode: "single",
									allowUnsort: true
								},
								pageable: true,
								resizable: true,
								dataBound: function() {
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
								},
								columns: result.header
							});
							
							if ( self.SortAttrs.length > 0 ){
								var grid = $('#data').data("kendoGrid");
								grid.dataSource.sort({field: "A_" + self.SortAttrs[0].Attr, dir: self.SortAttrs[0].Value});
							}
						};
						
						$("#excelExportAll").on("change", function(e) {
							$('#data').data("kendoGrid").options.excel.allPages = $(this).is(':checked');
						});
						
					}
					else {
						kendo.ui.progress($('#data'), false);
						
						self.errorMessage.kendoDialog({
							width: "400px",
							title: "Error message from Content Server",
							closable: true,
							modal: true,
							content: "<p>"+result.errMsg+"<p>"
						});//.open();
						self.errorMessage.data("kendoDialog").open();
					}
				},
				buildClientGrid : function() {
					kendo.ui.progress( $('#data'), true );
					$.ajax( {
						url: self.urlPrefix + '?func=kpointegrations.getReportData',
						dataType: 'json',
						data: {
							nodeLocation: self.nodeLocation,
							categoryID: ( self.categoryID ) ? self.categoryID : 0,
							categories: ( self.categories ) ? self.categories : '{}',
							rData: JSON.stringify(self.rData),
							attrs: JSON.stringify(self.attrs),
							attrs_set: JSON.stringify(self.attrs_set),
							subtypes: "{" + ((self.subtypes)?self.subtypes.toString():"") + "}",
							serverSide: gVars.serverSide,
							additionalParams: self.additionalParamsKey
						},
						success: function( result ) {
							self.buildClientGrid2( result )
						},
						error: function( result ) {
							var resdpTxt = result.responseText.replace( /Status: 500/g, "").trim();
							var respObj = JSON.parse( resdpTxt );
							if( typeof respObj == 'object' && respObj.ok ){
								self.buildClientGrid2( respObj );
							} else {
								kendo.ui.progress($('#data'), false);
								self.errorMessage.kendoDialog({
									width: "400px",
									title: result.statusText,
									closable: true,
									modal: true,
									content: result.responseText
								});
								self.errorMessage.data("kendoDialog").open();
							}
						}
					});
				},
				getGridHeader : function() {
					
					return Promise.resolve( $.ajax({
						type: "POST",
						url: self.urlPrefix,
						data: {
							'func'	:	"kpointegrations.GetReportGridHeaderData",
							categoryID: (self.categoryID)?self.categoryID:0,
							categories: (self.categories)?self.categories:'{}',
							additionalParams: self.additionalParamsKey,
							'attrs': JSON.stringify(self.attrs)
						}
					} ) )
					.then( function( res ){
						return res
					} )
				},
				buildServerGrid : function() {
					kendo.ui.progress( $('#data'), true );
					return self.getGridHeader()
					.then( function( res ) {
						if( !res.ok ){
							throw new Error( res.errMsg );
						}
						self.gridHeader = res.data;
						$('#data').kendoGrid( {
							toolbar: [
								{ template:	'<input style="vertical-align:middle;" type="button" id="excelToExportAll" value="Export to Exel">'}
							],
							dataSource: {
								type: "odata",
								transport: {
									read: {
										url : self.urlPrefix,
										data:{
											func:"kpointegrations.GetReportGridPagingData",
											rData: JSON.stringify( self.rData ),
											attrs:JSON.stringify( self.attrs ),
											attrs_set: JSON.stringify(self.attrs_set),
											categoryID: (self.categoryID)?self.categoryID:0,
											categories: (self.categories)?self.categories:'{}',
											subtypes: "{"+((self.subtypes)?self.subtypes.toString():"")+"}",
											nodeLocation: self.nodeLocation
										},
										type:'post',
										dataType: "json"
									}
								},
								schema: {
									data:function( data ){
										return data.data
									},
									total: function( data ){
										return data.total
									}
								},
								pageSize: 20,
								serverPaging: true,
								serverFiltering: true,
								serverSorting: true
							},
							/*filterable: true,
							sortable: {
								mode: "single",
								allowUnsort: true
							},*/
							resizable: true,
							dataBound: function() {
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
								kendo.ui.progress($('#data'), false);
							},
							pageable: true,
							columns	:	self.gridHeader
						});
					} )
					.finally( function() {
						
					} )
				},
				run : function() {
					
					self.rData = {};
					var attrValue;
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
								if( !self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] ){
									self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] = {
												"type":"mdict",
												"values":[attrValue],
												"data":{ "tableName": tableName,
														 "pk":pk,
														 "catid":catid,
														 "attrid":attrid,
														 "dictid":dictid }
									};
								} else {
									self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ].values.push(attrValue)
								}
							}
						} )
					});
					
					var comboboxes = $("input[class='combobox_attr']").each( function ( i, el ){
						attrValue = $(this).data("kendoComboBox").value();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							if( !self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] ) {
								self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] = {"type":"dict","values":[attrValue]};
							} else {
								self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ].values.push(attrValue)
							}
						}
					});
					
					var ug_comboboxes = $("input[class='ug_combobox_attr']").each( function ( i, el ){
						attrValue = $(this).data("kendoComboBox").value();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							if( !self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] ) {
								self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] = {"type":"ug","values":[attrValue]};
							} else {
								self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ].values.push(attrValue)
							}
						}
					});
					
					var intPopups = $("input[class='intpopup_attr']").each( function ( i, el ){
						
						attrValue = $(this).data("kendoComboBox").value();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							if( !self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] ) {
								self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid") ] = {"type":"intpopup","values":[attrValue]};
							} else {
								self.rData[ $(this).attr("catid") + "_" + $(this).attr("attrid")].values.push(attrValue);
							}
						}
					});
					
					$.each( self.DateAttrs, function( i, el ){
						
						var datePickerFromPicker = $( "#date_from_" + el.categoryID + "_" + el.ID ).data( "kendoDateTimePicker" );
						var datePickerToPicker = $( "#date_to_" + el.categoryID + "_" + el.ID ).data( "kendoDateTimePicker" );
						
						var dateFrom = datePickerFromPicker.value();
						var dateTo = datePickerToPicker.value();
						
						if (	typeof dateFrom !== 'undefined' && dateFrom !== null && dateFrom != '' &&
								typeof dateTo !== 'undefined' && dateTo !== null && dateTo != '' ){
							self.rData[el.categoryID + "_" + el.ID] = {
								"type" : "date",
								"start" : moment( dateFrom ).format('YYYY-MM-DD HH:mm'),
								"end" : moment( dateTo ).format('YYYY-MM-DD HH:mm'),
								"additionalType" : el.Type
							};
						}
					});
					
					$.each(self.TextAttrValues, function(i, elem){
						
						if( !self.rData[ elem.Attr.categoryID + "_"+ elem.Attr.ID ] ) {
							self.rData[ elem.Attr.categoryID + "_"+ elem.Attr.ID ] = {"type": "text", "values": [elem.Value]};
						} else {
							self.rData[ elem.Attr.categoryID + "_"+ elem.Attr.ID ].values.push(elem.Value)
						}
					});
					
					$('#data').empty();
					$('#data').removeClass();
					
					$.each( self.TextAttrs, function( i, el ) {
						
						var attrValue = $( "#text_" + el.categoryID + "_" + el.ID ).val();
						if (typeof attrValue !== 'undefined' && attrValue != '') {
							
							let values = [];
							for (iEl of $("#textBoxContainer_" + el.categoryID + "_" + el.ID).find("input")) {
								values.push($(iEl).val());
							};
							console.log(values);
							self.rData[el.categoryID + "_" + el.ID] = {
								"type"  : "text",
								"values" : values,
								"additionalType" : el.Type
							};
						}
					});
					if( gVars.serverSide ){
						self.buildServerGrid();
					} else {
						self.buildClientGrid();
					}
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
					return  d
				},
				
				delMDictRow: function( e ) {
					var el = e.event.target,
						attrid = $(el).attr("attrid"),
						catid =  $(el).attr("catid"),
						containerid = $(el).attr("containerid"),
						ordernumber = $(el).attr("ordernumber");
					$("#delcont_" + catid + "_" + attrid + "_" + ordernumber ).remove();
					$("#br_" + catid + "_" + attrid + "_" + ordernumber ).remove();
				},
				getRandomIntInclusive: function(min, max) {
					  min = Math.ceil(min);
					  max = Math.floor(max);
					  return Math.floor(Math.random() * (max - min + 1)) + min;
				},
				
				addTextRow: function( e ) {
					
					var el = e.event.target,
					attrid = $(el).attr( "attrid" ),
					catid = $(el).attr( "catid" ),
					containerid = $(el).attr( "containerid" ),
					attrdisplayname = $(el).attr("attrdisplayname"),
					//selectGroup = $(el).attr("selectGroup"),
					randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_"  + catid + "_" + attrid + "_" + randomId + "' > " + 
					"<div id = 'delcont_"  + catid + "_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
							"<input 	id = 'userOfGroup_" + catid + "_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"catid = '" + catid + "' " +
										"class='k-textbox text_attr' " +
										"placeholder = '" + attrdisplayname + "...' " +
										"style = 'width: 230px;' /> " +
							"<button id='delButton_" + catid + "_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"catid = '" + catid + "' " +
										//"selectGroup = '" + selectGroup + "' " +
										"ordernumber = '" + randomId + "' " +
										"containerid = 'textBoxContainer_" + attrid + "' " +
										"class = 'k-button mdictAddButton' " +
										"title='Remove filter value'>-</button> " +
					"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + catid + "_" + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					var elem = self.TextAttrs.find(x => (x.ID === parseInt(attrid) && x.categoryID == parseInt(catid)));
					self.setTextBox( attrid + "_"+ randomId , elem/*, selectGroup*/ );
				},
				
				addUserOfGroupRow: function( e ) {
					
					var el = e.event.target,
					attrid = $(el).attr( "attrid" ),
					catid = $(el).attr( "catid" ),
					containerid = $(el).attr( "containerid" ),
					attrdisplayname = $(el).attr("attrdisplayname"),
					selectGroup = $(el).attr("selectGroup"),
					randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_"  + catid + "_" + attrid + "_" + randomId + "' > " + 
					"<div id = 'delcont_"  + catid + "_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
							"<input 	id = 'userOfGroup_" + catid + "_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"catid = '" + catid + "' " +
										"class = 'ug_combobox_attr' " +
										"placeholder = 'Select " + attrdisplayname + "...' " +
										"style = 'width: 230px;' /> " +
							"<button id='delButton_" + catid + "_" + attrid + "_" + randomId + "' " +
										"attrid = '" + attrid + "' " +
										"catid = '" + catid + "' " +
										"selectGroup = '" + selectGroup + "' " +
										"ordernumber = '" + randomId + "' " +
										"containerid = 'userOfGroupContainer_" + attrid + "' " +
										"class = 'k-button mdictAddButton' " +
										"title='Remove filter value'>-</button> " +
					"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + catid + "_" + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					var elem = self.UserOfGroupAttrs.find(x => (x.ID === parseInt(attrid) && x.categoryID == parseInt(catid)));
					self.setUserOfGroupKendoCombobox( attrid + "_"+ randomId , elem, selectGroup );
				},
				addDictRow : function( e ){
					var el = e.event.target,
					attrid = $(el).attr("attrid"),
					catid =  $(el).attr("catid"),
					containerid = $(el).attr("containerid"),
					attrdisplayname = $(el).attr("attrdisplayname"),
					dictid = $(el).attr("dictid"),
					dictionaryTableName = $(el).attr("dicttablename"),
					currentprimarykey = $(el).attr("currentprimarykey"),
					//countExist = $("#" +containerid).find(".delcont").length;
					randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_"  + catid + "_" + attrid + "_" + randomId + "' > " + 
							"<div id = 'delcont_"  + catid + "_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
									"<input 	id = 'dict_"  + catid + "_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"catid = '" + catid + "' " +
												"class = 'combobox_attr' " +
												"placeholder = 'Select " + attrdisplayname + "...' " +
												"style = 'width: 230px;' /> " +
									"<button id='delButton_" + catid + "_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"catid = '" + catid + "' " +
												"ordernumber = '" + randomId + "' " +
												"containerid = 'dictContainer_" + attrid + "' " +
												"class = 'k-button mdictAddButton' " +
												"title='Remove filter value'>-</button> " +
							"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + catid + "_" + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					
					self.setDictKendoCombobox(	attrid, 
										"_" + randomId, 
										{ 
											categoryID:catid,
											DictionaryID:dictid,
											DictionaryTableName:dictionaryTableName,
											CurrentPrimaryKey:currentprimarykey
										} )
				},
				addMDictRow : function( e ) {
					var el = e.event.target,
						attrid = $(el).attr("attrid"),
						catid =  $(el).attr("catid"),
						containerid = $(el).attr("containerid"),
						attrdisplayname = $(el).attr("attrdisplayname"),
						dictid = $(el).attr("dictid"),
						dictionaryTableName = $(el).attr("dicttablename"),
						currentprimarykey = $(el).attr("currentprimarykey"),
						//countExist = $("#" +containerid).find(".delcont").length;
						randomId = self.getRandomIntInclusive(1000, 9999);
					
					var rowTemplate = 	"<br id = 'br_" + catid + "_" + attrid + "_" + randomId + "' > " + 
							"<div id = 'delcont_" + catid + "_" + attrid + "_" + randomId + "' class='delcont' style='display:inlineblock;' style='width: 260px;'> " +
									"<input 	id = 'dict_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"catid = '" + catid + "' " +
												"class = 'm_combobox_attr' " +
												"placeholder = 'Select " + attrdisplayname + "...' " +
												"style = 'width: 230px;' /> " +
									"<button id='delButton_" + catid + "_" + attrid + "_" + randomId + "' " +
												"attrid = '" + attrid + "' " +
												"catid = '" + catid + "' " +
												"ordernumber = '" + randomId + "' " +
												"containerid = 'dictContainer_" + attrid + "' " +
												"class = 'k-button mdictAddButton' " +
												"title='Remove filter value'>-</button> " +
							"</div>"
					$("#" + containerid ).append( rowTemplate );
					
					$('#delButton_' + catid + "_" + attrid + '_' + randomId).kendoButton({
						click: self.delMDictRow
					});
					
					self.setDictKendoCombobox(	attrid, 
										"_" + randomId, 
										{ 	
											categoryID:catid,
											DictionaryID:dictid,
											DictionaryTableName:dictionaryTableName,
											CurrentPrimaryKey:currentprimarykey
										} )
				},
				
				setTextBox: function( id, el/*, sg*/ ){
					
					if ([10, -1, 11, 650, 651, 616, 691, 10888, 631].includes(el.Type)) {
						
						$("#addButton_" + el.categoryID + "_" + id + "_0" ).kendoButton({
							click: this.addTextRow
						});
					}
				},
				
				setUserOfGroupKendoCombobox: function( id, el, sg ){
					var combo = $("#userOfGroup_" + el.categoryID + "_" + id).kendoComboBox({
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
							comboID: "#userOfGroup_" + el.categoryID + "_" + id,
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
					
					$("#userOfGroup_" + el.categoryID + "_" + id ).data("kendoComboBox").setDataSource(dataSource);
					if( el.Type == 614 ){
						$("#addButton_" + el.categoryID + "_" + id + "_0" ).kendoButton({
							click: this.addUserOfGroupRow
						});
					}
				},
				setDictKendoCombobox: function( id, postfix, el ) {
					var combo = $("#dict_" + el.categoryID + "_" + id + postfix).kendoComboBox({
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
					var dataSource = new kendo.data.DataSource( {
						dataType: 'json',
						serverFiltering: true,
						transport: {
							currentDictionaryID:el.DictionaryID,
							dictionaryTableName:el.DictionaryTableName,
							currentPrimaryKey:el.CurrentPrimaryKey,
							comboID: "#dict_" + el.categoryID + "_" + id + postfix,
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
					
					$("#dict_" + el.categoryID + "_" + id + postfix).data("kendoComboBox").setDataSource(dataSource);
					if( el.Type == 620 ){
						$("#addButton_" + el.categoryID + "_" + id + postfix ).kendoButton({
							click: this.addMDictRow
						});
					}
					if( el.Type == 600 ){
						$("#addButton_" + el.categoryID + "_" + id + "_0" ).kendoButton({
							click: this.addDictRow
						});
					}
				},
				createServerReport: function() {
					kendo.ui.progress( $('#data'), true );
					return Promise.resolve( $.ajax({
						type: "POST",
						url: self.urlPrefix,
						data: {
							'func'	:	"kpointegrations.createServerReport",
							nodeLocation: self.nodeLocation,
							categoryID: (self.categoryID)?self.categoryID:0,
							categories: (self.categories)?self.categories:'{}',
							rData: JSON.stringify(self.rData),
							attrs: JSON.stringify(self.attrs),
							subtypes: "{"+((self.subtypes)?self.subtypes.toString():"")+"}",
							serverSide: gVars.serverSide
						}
					} ) )
					.then( function( res ){
						if( !res.ok ) {
							throw new Error( res.errMsg );
						}
						kendo.ui.progress( $('#data'), false );
						self.errorMessage.kendoDialog({
							width: "400px",
							title: "",
							closable: true,
							modal: true,
							content: "<p>Generate of report may be long time. For view result please go to this <a href='" + gVars.url + "?func=ll&objId=" + res.parent + "&objAction=browse'>folder</a>.<p>"
						});
						self.errorMessage.data("kendoDialog").open();
						return true
					} )
					.caught( function( err ) {
						kendo.ui.progress( $('#data'), false );
						self.errorMessage.kendoDialog({
							width: "400px",
							title: "Error message from Content Server",
							closable: true,
							modal: true,
							content: "<p>"+err.message+"<p>"
						});
						self.errorMessage.data("kendoDialog").open();
					} )
					.finally( function() {
						
					} )
				},
				init: function(){
					self.errorMessage = $("#messageDialog");
					$.each(this.DictionaryAttrs, function(i,el){
						var dataTextField, idPostfix = '';
						if(el.Type == 620 ){
							idPostfix = '_0';
						}
						self.setDictKendoCombobox( el.ID, idPostfix, el );
					});
					
					kendo.culture().calendar.firstDay = 1; //set Monday as first day of week
					$.each(this.DateAttrs, function(i,elem){
						
						var from_dtp = $("#date_from_" + elem.categoryID +"_" + elem.ID).kendoDateTimePicker({
							format: "dd/MM/yyyy HH:mm",
							timeFormat: "HH:mm",
							interval: 30,
							//labels: false,
							dateInput: true
						}).data("kendoDateTimePicker");
						var clearFromButton = '<span class="k-link k-link-clear" title="Clear date range" aria-label="Clear the DateTimePicker"><span unselectable="on" class="k-icon k-i-close" aria-controls="date_'+ elem.ID + '"></span></span>';
						from_dtp.wrapper.find(".k-select").append(clearFromButton);
						//
						var to_dtp = $("#date_to_" + elem.categoryID +"_" + elem.ID).kendoDateTimePicker({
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
						$("#intpopup_" + elem.categoryID + "_" + elem.ID).kendoComboBox({
							dataSource: elem.ValidValues
						});
					});
					
					$.each(this.UserOfGroupAttrs, function( i, el ){
						self.setUserOfGroupKendoCombobox( el.ID, el );
					});
					
					$.each(this.TextAttrs, function( i, el ){
						
						self.setTextBox( el.ID, el );
					});
					
					$(document).on("click", "#excelToExportAll", function( e ){
						self.createServerReport();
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