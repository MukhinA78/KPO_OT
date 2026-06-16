var SAPMSelect = (function () {
	
	// constructor
	SAPMSelect = function ( fieldPrefix, settings, messages, url ) {
		var	_fieldPrefix = fieldPrefix;
		var _dataTemplate;
		var	_urlPrefix = url;
		var _settingsData = settings; 
		var _messagesData = messages; 
		var sortParams=[];
		var tableData={};
		var rawTableData;
		
		var makeResizableColumns = function() {
			$("."+_fieldPrefix+"__resizableHeader").resizable({
			  handles: "e",
			  //minHeight: 20,
			  maxHeight: 160,
			  minWidth: 40,
			  resize: function (event, ui) {
				var sizerID = "#" + $(event.target).attr("id") + "-sizer";
				$(sizerID).width(ui.size.width);
				$( "#" + _fieldPrefix +"_popup_block_page_content").height( $( "#" + _fieldPrefix +"_popup_block_content").height() - 90 );
			  }
		  	});
		};
		var getTableDataOfRawData = function( rawData ){
			console.log(" rewData :", rawData );
			var header = [];
			var odd = true;
			var mapObj = _.find( _settingsData.DataMapping, {"selected": true } ); 
			console.log("mapObj: ", mapObj );
			if ( mapObj && mapObj.fieldName && mapObj.viewFieldName ) {
				var fieldName = mapObj.fieldName, viewFieldName = mapObj.viewFieldName;
				var valuesData = [];
				_.forEach( rawData, function( item ) {
					if( item[ fieldName ] != undefined && item[ fieldName ] != null ){
						var buf1 =[], selectedValue = "";
						// work header
						for (a in item ){
							var obj = _.find( _settingsData.DataMapping,{ "fieldName": a } );
							if( obj ) {
								// Horizontal orientation
								var obj1 = _.find( header, {"fieldName": a });
								if( !obj1 ) {
									if( obj.viewFieldName && obj.fieldName ){
										header.push( {
											"viewFieldName": obj.viewFieldName,
											"fieldName":obj.fieldName,
											"selected":obj.selected
										} );
									}
								}
							}
						}
						var endItem={};
						// 
						var endHeader = [];
						_.forEach( _settingsData.DataMapping, function( he ) {
							var te = _.find( header, {"fieldName": he.fieldName });
							if( te ) {
								endHeader.push( te );
								endItem[ he.fieldName ] = item[ he.fieldName ]
							}
						} )
						header = endHeader;
						// work elements
						for (a in endItem ){
							var obj = _.find( header,{ "fieldName": a } );
							if( obj ) {
								var el = {};
								var selectedMValue = []
								_.forEach( header, function( he ) {
									if( he.selected ) {
										selectedMValue.push( { "value":endItem[ he.fieldName ], "viewFieldName": he.viewFieldName, "fieldName": he.fieldName, } );
									}
								} );
								el['val'] = endItem[a];
								el['paramName'] = a;
								el['viewParamName'] = obj.viewFieldName;
								el['selectedValue'] = JSON.stringify( selectedMValue );//endItem[ mapObj.fieldName ];
								el['selected'] = obj.selected;
								
								if( mapObj.fieldName === a ) {
									selectedValue =  JSON.stringify( selectedMValue );//el['val'];
									el['selectedValue'] = selectedValue;
								}
								buf1.push(el);
							}
						}
						if( odd ){
							odd = false;
						} else {
							odd = true;
						}
						valuesData.push( {"value":{"data":buf1 }, "selectedValue":selectedValue, "odd": odd } );
					}
				});
				if( valuesData.length > 0 ) {
					tableData = { "header": header,"data": valuesData };
					return tableData;
				} else {
					throw new Error( _messagesData.NoViewDataXLATEMsg );
				}
			} else {
				throw new Error( _messagesData.MapValuesIsNotCorrectXLATEMsg );
			}
		};
		
		var _loadSAPData = function() {
			try {
				$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
				$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
				$( "#" + _fieldPrefix +"_popup_block_footer_error").html( "" );
				if( !_settingsData.SAPSystemID ){
					throw new Error( ( _messagesData.SAPSystemIDIsNotAssignedXLATEMsg ) ? _messagesData.SAPSystemIDIsNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.RFCName ){
					throw new Error( ( _messagesData.RFCNameNotAssignedXLATEMsg ) ? _messagesData.RFCNameNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.RFCOutputParam ){
					throw new Error( ( _messagesData.RFCOutputParamNotAssignedXLATEMsg ) ? _messagesData.RFCOutputParamNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.RFCInputParam ){
					throw new Error( ( _messagesData.RFCInputParamNotAssignedXLATEMsg ) ? _messagesData.RFCInputParamNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.RFCInputAttributeValue ){
					throw new Error( ( _messagesData.RFCInputAttributeValueNotAssignedXLATEMsg ) ? _messagesData.RFCInputAttributeValueNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.RFCInputCategoryValue ){
					throw new Error( ( _messagesData.RFCInputCategoryValueNotAssignedXLATEMsg ) ? _messagesData.RFCInputCategoryValueNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.DataMapping || _settingsData.DataMapping.length == 0 ){
					throw new Error( ( _messagesData.DataMappingNotAssignedXLATEMsg ) ? _messagesData.DataMappingNotAssignedXLATEMsg : "Undefined error" );
				}
				if( !_settingsData.objID ){
					throw new Error( ( _messagesData.NotObjIDXLATEMsg ) ? _messagesData.NotObjIDXLATEMsg : "Undefined error" );
				}
				var linkVal = "";
				if( _settingsData.LinkAttrInCurCat) {
					var _v = $( "#"+_settingsData.LinkAttrFieldName + "_ID" ).val(), 
						_v1 = $( "#"+_settingsData.LinkAttrFieldName + "_searchAttrView" ).val();
					linkVal = (_v)?_v:_v1;
				}
				// do SAP request
				
				$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'inline-block'});
				return Promise.resolve( $.ajax({
					type: "POST",
					url: _urlPrefix,
					data: {
						"func"	:	"pawdattributes.getDataForAttrSapSelect",
						"SAPSystemID"	:	_settingsData.SAPSystemID,
						"RFCName"	:	_settingsData.RFCName,
						"RFCOutputParam"	:	_settingsData.RFCOutputParam,
						"RFCInputParam"	:	_settingsData.RFCInputParam,
						"RFCInputAttributeValue"	:	_settingsData.RFCInputAttributeValue,
						"RFCInputCategoryValue"	:	_settingsData.RFCInputCategoryValue,
						"objID"	:	_settingsData.objID,
						"parentID"	:	_settingsData.parentID,
						"locationCurrentObj"	: _settingsData.locationCurrentObj,
						"cacheID": _settingsData.cacheID,
						"currentCategoryID": _settingsData.currentCategoryID,
						"LinkAttrInCurCat":_settingsData.LinkAttrInCurCat,
						"linkVal":linkVal
					}
				}) )
				.then( function( res ){
					if( res.ok ){
						rawTableData = res.data;
						var tableData = getTableDataOfRawData( rawTableData );
						if( tableData ) {
							if( tableData.data.length > 0 ) {
								tableData = { "header": tableData.header,"data": tableData.data };
								$( "#" + _fieldPrefix +"_popup_block_page_content").append( _dataTemplate( tableData ) );
							} else {
								throw new Error( _messagesData.NoViewDataXLATEMsg );
							}
						} else {
							throw new Error( _messagesData.MapValuesIsNotCorrectXLATEMsg );
						}
					} else {
						throw new Error( ( res.errMsg && res.errMsg != "null" ) ? res.errMsg : "Undefined error, incorrect response data format" );
					}
				} )
				.caught( function( err ) {
					$( "#" + _fieldPrefix +"_popup_block_footer_error").html( err.message );
				} )
				.finally( function() {
					$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
					makeResizableColumns();
				})
			} catch ( e ) {
				$( "#" + _fieldPrefix +"_popup_block_footer_error").html( e.message );
				$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
			}
		};
		
		$(document).on('click', '#'+ _fieldPrefix + '_headerId', function ( e, el ) {
			var sortField = $(this).data("fieldid");
			var sortFields=[], sortFieldsOrder=[];
			var checkObj = _.find( _settingsData.DataMapping, { fieldName: sortField, ordering: true } );
			if( checkObj ) { 
				$( "#" + _fieldPrefix +"_popup_block_page_content").html("");
				_.forEach( _settingsData.DataMapping, function( item ){
					if( sortField === item.fieldName ){
						if( item.order === "desc") {
							item.order = "asc";
						} else {
							item.order = "desc";
						}
						sortFields=[];
						sortFieldsOrder=[];
						sortFields.push( item.fieldName );
						sortFieldsOrder.push( item.order );
					} else {
						item.order = {};
					}
				});
				try{
					// Prepare to sort
					var sortRawTableData = _.sortByOrder(rawTableData, sortFields, sortFieldsOrder );
					var sortedTableData = getTableDataOfRawData( sortRawTableData );
					//
					if( sortedTableData ) {
						if( sortedTableData.data.length > 0 ) {
							sortedTableData = { "header": sortedTableData.header,"data": sortedTableData.data };
							$( "#" + _fieldPrefix +"_popup_block_page_content").append( _dataTemplate( sortedTableData ) );
							makeResizableColumns();
							_.forEach( _settingsData.DataMapping, function( item ){
								if( sortField === item.fieldName ){
									if( item.order === "desc") {
										$('#'+ _fieldPrefix + '_headerField_' + sortField +'_up').css('display','none');
										$('#'+ _fieldPrefix + '_headerField_' + sortField +'_down').css('display','block');										
									} else {
										$('#'+ _fieldPrefix + '_headerField_' + sortField +'_up').css('display','block');
										$('#'+ _fieldPrefix + '_headerField_' + sortField +'_down').css('display','none');
									}
								}
							});
						} else {
							throw new Error( _messagesData.NoViewDataXLATEMsg );
						}
					} else {
						throw new Error( _messagesData.MapValuesIsNotCorrectXLATEMsg );
					}
					//
				} catch( e ) {
					$( "#" + _fieldPrefix +"_popup_block_footer_error").html( e.message );
				}
				
			}
		});
		
		_dataTemplate = Handlebars.compile( $( "#" + _fieldPrefix + "_dataTemplate").html() );
		$( "#" + _fieldPrefix + "_selectValueButton" ).on("click", function(){
			$( "#" + _fieldPrefix + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
			$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'inline-block'});
			_loadSAPData();
		});
		$( "#" + _fieldPrefix + "_closeTopWindow" ).on("click", function(){
			sortParams=[];
			$( "#" + _fieldPrefix + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
			$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
		});
		$( "#" + _fieldPrefix + "_Clear" ).on("click", function(){
			$( "#" + _fieldPrefix + "_ID" ).val( null );
			$( "#" + _fieldPrefix + "_displayValue" ).html( "" );
			$( "#" + _fieldPrefix + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
			$( "#" + _fieldPrefix + "_popup_block_page_loading" ).css({'display' : 'none'});
			$( "#" + _fieldPrefix +"_popup_block_page_content").html( "" );
		});
		$( "#" + _fieldPrefix + "_popup_block_content").draggable({ handle:'.popup_block_header_text'});
		$( "#" + _fieldPrefix + "_popup_block_content" ).resizable({minHeight: 250,minWidth: 200});
		
		$(document).on('resize', '#'+ _fieldPrefix + '_popup_block_content', function ( e, el ) {
			$( "#" + _fieldPrefix +"_popup_block_page_content").height( el.size.height - 90 );
		});
		
		$(document).on('click', '.sapValuesItem', function () {
			var val = $(this).data("value");
			var pref = $(this).data("prefix");
			if( ( val != null && val != undefined ) && pref ) {
				try{
					if( val.length > 0 ) {
						var realVal = JSON.stringify( val );
						var viewVal = "";
						_.forEach( val, function( v ) {
							viewVal += v.viewFieldName + "&nbsp;:&nbsp;" + v.value + "</br>"
						} );
						$( "#" + pref + "_ID" ).val( realVal );
						$( "#" + pref + "_displayValue" ).html( viewVal );
						$( "#" + pref + "_selectWindow" ).css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
						$( "#" + pref + "_popup_block_page_loading" ).css({'display' : 'none'});
						$( "#" + pref +"_popup_block_page_content").html( "" );
					}
				} catch( e ) {
					if( console ) {
						console.log( e.message );
					}
				}
			}
		});	  
	};

	// prototype
	SAPMSelect.prototype = {
		constructor: SAPMSelect
	};
	// return module
	return SAPMSelect;
})();