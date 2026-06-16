Ext.define('KPODictionariesAttr.controller.main', {
	extend: 'Ext.app.Controller',
	init: function() {
		String.prototype.format = String.prototype.f = function () {
			var args = arguments;
			return this.replace(/\{\{|\}\}|\{(\d+)\}/g, function (m, n) {
				if (m == "{{") { return "{"; }
				if (m == "}}") { return "}"; }
				return args[n];
			});
		};
	},
	doRequest : function( params ){
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: params
		} ) )
		.then( function( res ){
			if( res.OK || res.ok ) {
				return res;
			} else {
				throw new Error( res.errMsg );
			}
		} )
	},
	BrowseCS : function( fieldPrefix, subtype, rootRefObj ) {
		if( rootRefObj ) {
			window.open( urlPrefix + "?func=ll&objId=" + rootRefObj + "&objAction=targetBrowse&headerLabel=" + encodeURIComponent( attrXLATEMsg.SelectObjectXLATEMsg ) + "&selectScreen=%7B" + subtype + "%7D&formname=Form_AddDictionaryValues&fieldprefix=" + fieldPrefix, '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');
		} else {
			window.open( urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + encodeURIComponent( attrXLATEMsg.SelectObjectXLATEMsg ) + "&selectScreen=%7B" + subtype + "%7D&formname=Form_AddDictionaryValues&fieldprefix=" + fieldPrefix, '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');
		}	
	},
	saveDataToDictionary: function( DictID, currentDictionaryStructureData, showtype, pk, pkValue, app, scope ) {
		var noFillAttrsStr = ""
		var count = currentDictionaryStructureData.length, i = 0;
		var dataObject = [{
			"DictID":DictID.toString(),
			"AttrsData":[]
		}];
		var do_Save = false;
		var IsNotFillingRequired = false;
		var IsNotFillErrorStr = "";
		
		AttrsChange = false;
		for ( i = 0; i<count; i++ ) {
			
			var item = currentDictionaryStructureData[i];
			if( item.DisplayAttrName == '...' ){
				continue
			}
			var elID = 'FormAttrData' + item.InternalAttrName
			var elValue, elDisplayValue = "";
			
			if( !item.IsAPrimaryKey ){
				if ( item.InternalDataType == 'UserAndGroups' ) {
					elValue = Ext.getCmp( elID + "_ID" ).getValue();
					elDisplayValue = Ext.getCmp( elID + "_Name" ).getValue();
				}else if ( item.InternalDataType == 'ObjectRef' ) {
					elValue = Ext.getCmp( elID + "_ID" ).getValue();
					elDisplayValue = Ext.getCmp( elID + "_Path" ).getValue();
				}else if ( item.InternalDataType == 'DictRef' ){
					elValue = Ext.getCmp( elID + "_Dict" ).getValue();
				}else if ( item.InternalDataType == 'Date' ) {
					elValue = Ext.getCmp( elID ).getValue();
					if( elValue ) {
						elValue = Ext.Date.format( new Date( elValue ),'Y-m-d h:m:s' );
					}
				} else {
					elValue = Ext.getCmp( elID ).getValue();
				};
				if( elValue && typeof elValue == 'string' ){
					elValue = elValue.trim();
				};
				if( elValue === '' ) {
					elValue = undefined;
				};
				if( elValue !== 0 ) {
					elValue = ( elValue ) ? encodeURI( elValue ).toString() : "undefined";
				}
				if( elValue === 0 ) {
					elValue = '0';
				}
				var attrObj = {
					"DisplayAttrName": encodeURI( item.DisplayAttrName ),
					"InternalAttrName": encodeURI( item.InternalAttrName ),
					"InternalDataType": encodeURI( item.InternalDataType ),
					"ID": (item.ID)?item.ID.toString():"null",
					"DisplayOrder": (item.DisplayOrder)?item.DisplayOrder.toString():"null",
					"IsRequired": (item.IsRequired)?item.IsRequired.toString():"0",
					"IsFiltering": (item.IsFiltering)?item.IsFiltering.toString():"0",
					"IsOrdering": (item.IsOrdering)?item.IsOrdering.toString():"0",
					"IsShowInTable": (item.IsShowInTable)?item.IsShowInTable.toString():"0",
					"IsShowInChoice": (item.IsShowInChoice)?item.IsShowInChoice.toString():"0",
					"IsShowInAttribute": (item.IsShowInAttribute)?item.IsShowInAttribute.toString():"0",
					"IsShowInFacet": (item.IsShowInFacet)?item.IsShowInFacet.toString():"0",
					"AttrDisplayType": item.AttrDisplayType,
					"AttrValuesDivider": encodeURI( item.AttrValuesDivider ),
					"refDictId": (item.refDictId)?item.refDictId.toString():"null",
					"refSubtypeId": (item.refSubtypeId)?item.refSubtypeId.toString():"null",
					"refRootObj": (item.refRootObj)?item.refRootObj.toString():"null",
					"attrDisplayValue": (elDisplayValue)?encodeURI( elDisplayValue ).toString():"",
					"attrValue": elValue
				};
				dataObject[0].AttrsData.push( attrObj );
				if( item.IsRequired && (	elValue == null ||
											elValue == undefined ||
											elValue === '' || 
											(	item.InternalDataType in [ 'String', 'LongString' ] && 
												elValue.replace(/ /g,'') === ''
											)
										)
				) {
					IsNotFillingRequired = true;
					if( noFillAttrsStr != "" ) {
						noFillAttrsStr += ",";
					}
					noFillAttrsStr += "[" + item.DisplayAttrName + "]";
				};
				if( elValue != null && elValue != undefined && elValue != '' ) {
					if (  typeof elValue == 'string' && elValue.replace(/ /g,'') != '' ) {
						do_Save = true;
					} else {
						if ( typeof elValue != 'string' ) {
							do_Save = true;
						}
					};
				};
			}
		};
		
		dataObject[0]["ShowRecordInSearch"] = ( ( Ext.getCmp( "show_Record_In_Search_ID" ).checked )?"1":"0" ).toString();
		dataObject[0]["ShowRecordInAttr"] = ( ( Ext.getCmp( "show_Record_In_Attr_ID" ).checked )?"1":"0" ).toString();
		
		if( !IsNotFillingRequired ){
			if ( do_Save ){
				var params = {
					"func"		: "kpodictionaries.SaveValueToDictionary",
					"Data"		: JSON.stringify( dataObject ),
					"UpdateType": showtype,
					"pk": pk, 
					"pkValue": pkValue 
				};
				this.doRequest( params )
				.then( function( data ) {
					Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.ValueSavedSuccessXLATEMsg );
					scope.selectAttrDataStore.load();
					app.dictAttrForm.AddDictionaryValueWin.close();
				} )
				.caught( function( err ) {
					Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
				} )
			} else {
				Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.AllFilesIsEmptyXLATEMsg );
			}
		}else{
			var err = attrXLATEMsg.RequiredFilesIsEmptyXLATEMsg;
			IsNotFillErrorStr = err.format( err, "<span style='color:red'>"+noFillAttrsStr+"</span>"/*item.DisplayAttrName*/ );
			Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, IsNotFillErrorStr );
		}
	},
	BrowseDict : function( fieldPrefix, dictid, NoShowInAttr ){
		var self = this;
		var editSysReferenceAttrDataStore = Ext.create( 'KPODictionariesAttr.store.editSysReferenceAttrDataStore', fieldPrefix, dictid, NoShowInAttr, this );
		var CreateViewDictionaryWindow = Ext.create('widget.window',{
				title: attrXLATEMsg.DataOfDictionaryXLATEMsg,
				icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
				tooltip: attrXLATEMsg.DataOfDictionaryXLATEMsg,
				autoHeight: true,
				autoScroll: true,
				maximizable: false,
				bodyCls:'red',
				bodyPadding:'0px',
				bodyStyle: 'background-color:white',
				closeAction: 'hide',
				shadow: true,
				resizable: false,
				draggable: true,
				closable: true,
				modal: true,
				headerPosition: 'top',
				width: 700,
				layout: {
					type: 'vbox',
					align: 'stretch'
				},
				items: [ {
					xtype: 'grid',
					margin:0,
					border:0,
					id:'DictionaryDetailsGridID',
					//title: DictionaryDataXLATEMsg,
					height: 500,
					bodyStyle: 'background-color:white',
					store: editSysReferenceAttrDataStore,
					columns: [],
					listeners: {
						itemdblclick: function( dv, record, item, index, e ) {
							
							var visDataStr = '', addToView = false;
							var AttrValuesDivider = "";
							for( i_rec in record.data ) {
								for( di = 0; di<self.SelectedDictStrureData.columnData.length; di++){
									var ch = self.SelectedDictStrureData.columnData[di];
									if( ch.IsShowInAttribute && ch.dataIndex == i_rec ) {
										addToView = true;
										AttrValuesDivider = ch.AttrValuesDivider;
										if( AttrValuesDivider == undefined ) AttrValuesDivider = '';
									}
								}
								if( addToView ){
									valData = record.data[ i_rec ];
									if ( valData != undefined && valData != '' && i_rec != 'rownumber' ) {
										if( visDataStr != '' ) {
											visDataStr += ' ' + AttrValuesDivider + ' ';
										}
										visDataStr += valData;
									}
									addToView = false;
								}
							}
							if( visDataStr == '' ) visDataStr = DataIsSelectedBotnotViewXLATEMsg;
							var value = record.get( currentSysAttrPrimaryKey );
							Ext.getCmp( fieldPrefix + "_Dict" ).setValue( value );
							Ext.getCmp( fieldPrefix + "_DictViewData" ).setValue( visDataStr );
							CreateViewDictionaryWindow.close();
						}
					}
				} ],
				bbar:[ {
						xtype: 'button',
						icon: imgModPrefix +'/img/templsave.png',
						text: attrXLATEMsg.SelectXLATEMsg,
						tooltip: attrXLATEMsg.SelectXLATEMsg,
						handler: function() {
							var selectedRow = Ext.getCmp('DictionaryDetailsGridID').getSelectionModel().getSelection();
							if ( selectedRow.length > 0 ) {
								var visDataStr = '', addToView = false;
								var AttrValuesDivider = "";
								record = selectedRow[0];
								for( i_rec in record.data ) {
									for( di = 0; di<self.SelectedDictStrureData.columnData.length; di++) {
										var ch = self.SelectedDictStrureData.columnData[di];
										if( ch.IsShowInAttribute && ch.dataIndex == i_rec ) {
											addToView = true;
											AttrValuesDivider = ch.AttrValuesDivider;
											if( AttrValuesDivider == undefined ) {
												AttrValuesDivider = '';
											}
										}
									}
									if( addToView ){
										valData = record.data[ i_rec ];
										if ( valData != undefined && valData != '' && i_rec != 'rownumber' ) {
											if( visDataStr != '' ) {
												visDataStr += ' ' + AttrValuesDivider + ' ';
											}
											visDataStr += valData;
										}
										addToView = false;
									}
								}
								if( visDataStr == '' ) {
									visDataStr = DataIsSelectedBotnotViewXLATEMsg;
								};
								var value = selectedRow[0].data[ currentSysAttrPrimaryKey ];
								Ext.getCmp( fieldPrefix + "_Dict" ).setValue( value );
								Ext.getCmp( fieldPrefix + "_DictViewData" ).setValue( visDataStr );
								CreateViewDictionaryWindow.close();
							} else {
								Ext.Msg.alert( WarninXLATEMsg, DictRowIsNotSelectXLATEMsg );
							}
						}
					},{	
						text: attrXLATEMsg.CloseXLATEMsg, 
						icon: imgModPrefix +'/img/iconcancel.png',
						tooltip: attrXLATEMsg.CloseXLATEMsg,
						handler : function() {
							CreateViewDictionaryWindow.close();
						}
					}, "->", {
						xtype: 'pagingtoolbar',
						store: editSysReferenceAttrDataStore,
						displayMsg:  "<b style='color:blue;'>" + attrXLATEMsg.recordsFromToAllXLATEMsg +'</b>',
						beforePageText: attrXLATEMsg.pageXLATEMsg,
						afterPageText : attrXLATEMsg.ofXLATEMsg,
						emptyMsg: "<b style='color:#FF7755;'>" + attrXLATEMsg.notRecordsXLATEMsg +'</b>',
						displayInfo: true
					}
				],
				listeners: {
					show:function(){
						editSysReferenceAttrDataStore.load();
					},
					close: function() {
						CreateViewDictionaryWindow.destroy();
					}
				}
			});
			
		if( !CreateViewDictionaryWindow.isVisible() ){
			CreateViewDictionaryWindow.show();
			if (CreateViewDictionaryWindow['center']) {
				CreateViewDictionaryWindow['center']();
			}
		}
	},
	
	showDictAttrsForm: function( DictID, adata, showtype, pk, pkValue, selectRecord, app, scope ) {
		var	visibleAdd = false, visibleUpdate = false, dataValues;
		currentDictionaryStructureData = adata.attrsStructure;
		AttrsChange = false;
		app.dictAttrForm = this;
		// 
		if ( showtype == 'add' ) {
			visibleAdd = true;
			visibleUpdate = false;
			dataValues = undefined;
		};
		if ( showtype == 'update' ) {
			visibleAdd = false;
			visibleUpdate = true;
			dataValues = adata.attrsValue;
		};
		if ( showtype == 'view' ) {
			visibleAdd = false;
			visibleUpdate = false;
			dataValues = adata.attrsValue;
		};
		var count = currentDictionaryStructureData.length;
		var i = 0, item_el = undefined;
		var lWidth = 150, val, displayVal;
		var ItemsAttrList  = new Array();
		for ( i=0; i<count; i++ ) {
			
			var item = currentDictionaryStructureData[i];
			
			var requiredSign = ''
			if ( item.IsRequired ){
				requiredSign = '<b><span style=\'color:red;\'>*</span></b>'
			};
			if ( item.InternalDataType == 'String' ){
				var intName = item.InternalAttrName;
				if ( dataValues != undefined ) {
					val = dataValues[  intName ]; 
				} else {
					val = '';
				};
				item_el = Ext.create('Ext.form.TextField', {
					fieldLabel: requiredSign + item.DisplayAttrName,
					labelWidth: lWidth,
					name: item.InternalAttrName,
					value: val,
					readOnly: ( showtype == 'view' )?true:false,
					id: 'FormAttrData' + intName,
					validator:function (value) {
						if (value.length < 0 || value.length > 256){
						
							var str = attrXLATEMsg.RequireLengthStringXLATEMsg;
							return  str.format( str, 0, 256 );
						}
						else return true;
					},
					listeners: {
						change: function(logEntry, newValue, oldValue, eOpts ){
							AttrsChange = true;
							this.isValid();
						}
					}
				});
			}
			if ( item.InternalDataType == 'LongString' ){
				var intName = item.InternalAttrName;
				if ( dataValues != undefined ){ 
					val = dataValues[ intName ]; 
					if (val != undefined && val != null ) {
						val = val.replace(/\\n/g,'\n');
					} else {
						val = '';
					}
				} else {
					val = '';
				}
				
				item_el = Ext.create('Ext.form.field.TextArea', {
					fieldLabel: requiredSign + item.DisplayAttrName,
					labelWidth: lWidth,
					name: item.InternalAttrName,
					readOnly: ( showtype == 'view' )?true:false,
					value: val,
					id: 'FormAttrData' + item.InternalAttrName,
					listeners: {
						change: function(logEntry, newValue, oldValue, eOpts ){
							AttrsChange = true;
						}
					}
				});
			};
			if ( item.InternalDataType == 'Integer' && !item.IsAPrimaryKey ){
				var intName = item.InternalAttrName;
				if ( dataValues  != undefined ) {
					val = dataValues[ intName ]; 
				} else {
					val = '';
				};				
				item_el = Ext.create('Ext.form.field.Number', {
					fieldLabel: requiredSign + item.DisplayAttrName,
					labelWidth: lWidth,
					minValue: 0,
					name: item.InternalAttrName,
					readOnly: ( showtype == 'view' )?true:false,
					value: val,
					readOnly: ( showtype == 'view' )?true:false,
					id: 'FormAttrData' + item.InternalAttrName,
					listeners: {
						change: function(logEntry, newValue, oldValue, eOpts ){
							AttrsChange = true;
						}
					}
				});
			}
			if ( item.InternalDataType == 'Date' && !item.IsAPrimaryKey ) {
				var intName = item.InternalAttrName;
				if ( dataValues  != undefined ){
					val = dataValues[ intName ];//'2018-07-06'// 
				} else {
					val = '';
				};
				item_el = Ext.create('Ext.form.field.Date', {
					format: item.DateFormat,
					fieldLabel: requiredSign + item.DisplayAttrName,
					labelWidth: lWidth,
					minValue: 0,
					name: item.InternalAttrName,
					readOnly: ( showtype == 'view' )?true:false,
					value: val,
					readOnly: ( showtype == 'view' )?true:false,
					id: 'FormAttrData' + item.InternalAttrName,
					listeners: {
						change: function(logEntry, newValue, oldValue, eOpts ){
							AttrsChange = true;
						}
					}
				});
			}
			if ( item.InternalDataType == 'DictRef' ){
				
				var refDictValue = item.refDictId;
				var internalNameSysRefAttrFrefix = item.InternalAttrName;
				if ( dataValues != undefined ) {
					val = dataValues[internalNameSysRefAttrFrefix]; 
				} else {
					val = '';
				};
				var visDataStr = '';
				includeToView = false;
				if ( selectRecord != undefined && selectRecord != null && selectRecord.length > 0 ) {
					for( i_rec in selectRecord[0].data ) {
						var chName = '';
						try{
							var id = 0, includeToView = false, divider = " ";
							for ( id = 0; id < adata.refAttrsStructure.length; id++ ){
								var ch = adata.refAttrsStructure[id];
								var rDId;
								chName = "ReferenceTableFieldPrefix_" + item.refDictId.toString() + "_"+ ch.InternalAttrName;
								if( chName == i_rec ){
									includeToView = true;
									divider = ch.AttrValuesDivider;
									break;
								}
							}
						} catch(e){
						}
						if( includeToView ){
							valData = selectRecord[0].data[ chName ];
							if ( valData != undefined && valData != '' && i_rec != 'rownumber' ) {
								if( visDataStr != '' ) {
									visDataStr += ' ' + divider + ' ';
								};
								visDataStr += valData;
							}
							break
						}
					}
				};
				
				item_el = Ext.create('Ext.panel.Panel', {
					border:0,
					bodyStyle: 'padding-bottom:5px;',
					InternalAttrName: item.InternalAttrName,
					layout: {
						type: 'hbox',
						align: 'center',
						pack: 'center'
					},
					items:[ {
						xtype:'numberfield',
						minValue: 0,
						readOnly: true,
						fieldLabel: item.DisplayAttrName,
						labelWidth: lWidth,
						id: 'FormAttrData' + internalNameSysRefAttrFrefix + "_Dict",
						name: 'FormAttrData' + internalNameSysRefAttrFrefix + "_Dict",
						value: val,
						hidden:true,
						listeners: {
							change: function(logEntry, newValue, oldValue, eOpts ){
								AttrsChange = true;
							}
						}
					}, {
						xtype:'panel',
						flex: 1,
						margin: "5 0 0 0",
						bodyStyle:{"background-color":"white"},
						readOnly: true,
						width: lWidth,
						name: 'FormAttrDataText' + internalNameSysRefAttrFrefix + "_DictViewData",
						html: requiredSign + item.DisplayAttrName + ":",
						border:0
					}, {
						xtype:'textfield',
						readOnly: true,
						id: 'FormAttrData' + internalNameSysRefAttrFrefix + "_DictViewData",
						name: 'FormAttrData' + internalNameSysRefAttrFrefix + "_DictViewData",
						value: visDataStr,
						width: 203
					}, {
						xtype:'button',
						width: 120,
						text: attrXLATEMsg.SelectRecordXLATEMsg,
						disabled:( showtype == 'view' )?true:false,
						refDictValue: refDictValue,
						internalNameSysRefAttrFrefix: internalNameSysRefAttrFrefix,
						handler:function(){
							AttrsChange = false;
							coNS.BrowseDict( 'FormAttrData' + this.internalNameSysRefAttrFrefix, this.refDictValue, true );
						}
					} ]
				} );
			};
			
			if ( item.InternalDataType == 'UserAndGroups' ){
				var intName = item.InternalAttrName;
				
				if ( dataValues != undefined ) {
					val = dataValues[ intName ]; 
				} else {
					val = '';
				};
				if ( dataValues != undefined ) {
					displayVal = dataValues[ intName + "_DisplayAttrValue" ];
				} else {
					displayVal = '';
				};
				item_el = Ext.create('Ext.panel.Panel', {
					layout:'hbox',
					border:0,
					bodyStyle: 'padding-bottom:5px;',
					items:[{
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel: item.DisplayAttrName,
						id: 'FormAttrData' + intName + "_ID",
						name: 'FormAttrData' + intName + "_ID",
						value: val,
						hidden:true,
						listeners: {
							change: function( logEntry, newValue, oldValue, eOpts ){
								AttrsChange = true;
							}
						}
					},{
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel:  item.DisplayAttrName,
						id: 'FormAttrData' + intName + "_SavedName",
						name: 'FormAttrData' + intName + "_SavedNeme",
						value: displayVal
						,hidden:true
					},{
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel: requiredSign + item.DisplayAttrName,
						labelWidth: lWidth,
						id: 'FormAttrData' + intName + "_Name",
						name: 'FormAttrData' + intName + "_Name",
						value: displayVal
					},{	xtype:'button',
						text: attrXLATEMsg.SelectObjectXLATEMsg,
						id: 'FormAttrData' + intName,
						disabled:( showtype == 'view' )?true:false,
						handler:function( ){
						
							BrowseUG( this.id )
						}
					}]
				});
			}
			
			if ( item.InternalDataType == 'ObjectRef' ){
				
				var subType = item.refSubtypeId,
					refRootObj = item.RootRef,
					intName = item.InternalAttrName;
				
				if ( dataValues != undefined ) {
					val = dataValues[ intName ];
				} else {
					val = '';
				};
				if ( dataValues != undefined ) {
					displayVal = dataValues[ intName + "_DisplayAttrValue" ]; 
				} else {
					displayVal = '';
				};
				item_el = Ext.create('Ext.panel.Panel', {
					layout:'hbox',
					border:0,
					bodyStyle: 'padding-bottom:5px;',
					items:[{
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel: item.DisplayAttrName,
						id: 'FormAttrData' + intName + "_ID",
						name: 'FormAttrData' + intName + "_ID",
						value: val,
						hidden:true,
						listeners: {
							change: function(logEntry, newValue, oldValue, eOpts ){
								AttrsChange = true;
							}
						}
					},{
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel:  item.DisplayAttrName,
						id: 'FormAttrData' + intName + "_PathSaved",
						name: 'FormAttrData' + intName + "_PathSaved",
						value: displayVal
						,hidden:true
					},{
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel: requiredSign + item.DisplayAttrName,
						labelWidth: lWidth,
						id: 'FormAttrData' + intName + "_Path",
						name: 'FormAttrData' + intName + "_Path",
						value: displayVal
						//,hidden:true
					},{	xtype:'button',
						text: attrXLATEMsg.SelectObjectXLATEMsg,
						id: 'FormAttrData' + intName,
						disabled:( showtype == 'view' )?true:false,
						handler:function() {
							coNS.BrowseCS( this.id, subType, refRootObj )
						}
					}]
				});
			}
			if ( item_el != undefined ){
				ItemsAttrList.push( item_el );
			}
		};	
		
		ItemsAttrList.push( {
			xtype: 'checkbox',
			id: 'show_Record_In_Attr_ID',
			fieldLabel: attrXLATEMsg.ShowRecordInAttrXLATEMsg,
			allowBlank: false,
			labelAlign: 'left',
			labelWidth: 150,
			fieldStyle : 'float:left;',
			checked : ( showtype == 'add' )?true:( (adata.attrsValue.showInAttr)?true:false ),
			//disabled:( showtype == 'view' )?true:false,
			disabled: true,
			labelStyle: 'font-weight:normal',
			readOnly: ( showtype == 'view' )?true:false,
			listeners:{
				change: function( logEntry, newValue, oldValue, eOpts ){
					AttrsChange = true;
				}
			}
		});
		ItemsAttrList.push({
			xtype: 'checkbox',
			id: 'show_Record_In_Search_ID',
			fieldLabel: attrXLATEMsg.ShowRecordInSearchXLATEMsg,
			allowBlank: false,
			labelAlign: 'left',
			labelWidth: 150,
			fieldStyle : 'float:left;',
			checked : ( showtype == 'add' )?true:( (adata.attrsValue.showInAttr)?true:false ),
			disabled: true,
			labelStyle: 'font-weight:normal',
			readOnly: ( showtype == 'view' )?true:false,
			listeners:{
				change: function( logEntry, newValue, oldValue, eOpts ){
					AttrsChange = true;
				}
			}
		});
		var coNS = this;
		var AttrsListPanel = Ext.create('Ext.panel.Panel', {
			height:'100%',
			border:0,
			region: 'center',
			bodyPadding:'5px',
			name: 'FormAddDictionaryValues',
			id: 'FormAddDictionaryValues',
			autoScroll: true,
			layout: {
				type: 'vbox',
				align: 'stretch'
			},
			items: ItemsAttrList,
			bbar:[{		
				xtype:'button',
				icon: imgModPrefix +'/img/iconsave.png',
				text: attrXLATEMsg.SaveDataXLATEMsg,
				tooltip: attrXLATEMsg.SaveDataXLATEMsg,
				hidden: !visibleAdd,
				handler: function() {
					coNS.saveDataToDictionary( DictID, currentDictionaryStructureData, showtype, pk, pkValue, app, scope );
				}
			},{		
				xtype:'button',
				icon: imgModPrefix +'/img/update.gif',
				tooltip: attrXLATEMsg.UpdateDataXLATEMsg,
				text: attrXLATEMsg.UpdateDataXLATEMsg,
				hidden: !visibleUpdate,
				handler: function() {
					coNS.saveDataToDictionary( DictID, currentDictionaryStructureData, showtype, pk, pkValue, app, scope );
				}
			},{	
				text: attrXLATEMsg.CloseXLATEMsg,
				tooltip: attrXLATEMsg.CloseXLATEMsg,
				icon: imgModPrefix +'/img/iconcancel.png',
				handler : function() {
					app.dictAttrForm.AddDictionaryValueWin.close();
				}
			} ]
		} );
		
		this.AddDictionaryValueWin = Ext.create('widget.window',{
			title: attrXLATEMsg.AddDataToDictionaryXLATEMsg,
			icon: imgModPrefix +'/img/customview.gif',  // Use a URL in the icon config
			tooltip: attrXLATEMsg.AddDataToDictionaryXLATEMsg,
			width: 500,
			height:500,
			//padding: 0,
			//autoScroll: true,
			maximizable: false,
			//bodyCls:'red',
			bodyPadding:'0px',
			bodyStyle: 'background-color:white',
			closeAction: 'hide',
			shadow: true,
			resizable: false,
			draggable: true,
			closable: true,
			modal: true,
			headerPosition: 'top',
			layout:'border',
			//items: [ AttrsListPanel ],
			html:"<form id='Form_AddDictionaryValues' style='height:100%; margin:0;padding:0' name='Form_AddDictionaryValues'></form>",
			listeners: {
				show: function() {
					//AddDictionaryValueWin.add( AttrsListPanel );
					//AddDictionaryValueWin.hide();
					//AddDictionaryValueWin.show();
					AttrsListPanel.render( 'Form_AddDictionaryValues' );
					var dockedItems = AttrsListPanel.items.items;	
					
					if ( showtype == 'view' ){
						var form = Ext.get('Form_AddDictionaryValues').select(".x-form-text", true); //.x-form-field
						for ( t = 0; t < form.elements.length; t++ ) {
							var el = form.elements[t];
							var elId = el.id;
							Ext.fly(elId).setStyle('color', 'gray');
						};
						
						for ( i = 0; i<dockedItems.length;i++ ){
							var xType = dockedItems[i].getXType();
							if ( xType=='textareafield' || xType == 'textfield' ) {
								dockedItems[i].setReadOnly(true);
							}
							if ( xType == 'panel' ) {
								var subItems = dockedItems[i].items.items;
								for ( n = 0; n < subItems.length; n++ ){
									xType = subItems[n].getXType();
									if ( xType == 'textfield' ) {
										subItems[n].setReadOnly(true);
									}else if( xType == 'button' ) {
										subItems[n].setDisabled(true);
									}
								}
							}
						}
					} else {
						for ( i = 0; i<dockedItems.length;i++ ){
							try{
								dockedItems[i].setReadOnly( false );
							} catch(e){
							}
						}
					}
				},
				beforeclose: function( win ) {
					if ( AttrsChange ){
						Ext.Msg.confirm( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.CloseWindowXLATEMsg, function( btn ) {
							if( btn === 'yes' ){
								app.dictAttrForm.AddDictionaryValueWin.destroy();
								win.close();
								AttrsListPanel.destroy();
								AttrsChange = false;
								return true;
							} else { return false; }
						} );
					} else {
						app.dictAttrForm.AddDictionaryValueWin.destroy();
						win.close();
						AttrsListPanel.destroy();
						AttrsChange = false;
						return true;
					}
					return false;
				},
				close: function() {
					//AddDictionaryValueWin.destroy();
					//win.close();
				}
			}
		});
		if ( showtype == 'add' ) {
			app.dictAttrForm.AddDictionaryValueWin.setTitle( attrXLATEMsg.AddDataToDictionaryXLATEMsg );
		}
		if ( showtype == 'update' ) {
			app.dictAttrForm.AddDictionaryValueWin.setTitle( attrXLATEMsg.UpdateDataToDictionaryXLATEMsg );
		}
		if ( showtype == 'view' ) {
			app.dictAttrForm.AddDictionaryValueWin.setTitle( attrXLATEMsg.ViewDataToDictionaryXLATEMsg );
		}
		app.dictAttrForm.AddDictionaryValueWin.show();
		if (this.AddDictionaryValueWin['center']) {
			this.AddDictionaryValueWin['center']();
		}
	}
} )