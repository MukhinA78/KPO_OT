
var MDictMAVAttribute = (function () {
	
	// constructor
	MDictMAVAttribute = function (	value,
									fieldPrefix,
									dictId,
									currentPrimaryKey,
									requestObjId,
									tableName,
									attributeName ) {
		
		var that			= this;
		this.fieldPrefix	= fieldPrefix;
		this.attributeName	= attributeName;
		this.dictId			= dictId;
		this.value			= value;
		this.primaryKey		= null;
		this.CurrentPrimaryKey = currentPrimaryKey;
		this.allFilteredSql = '';
		this.PrimaryKey		= null;
		this.requestObjId	= requestObjId;
		this.addedValues	= null;
		this.delValues		= null;
		this.addedValuesData = [];
		this.tableName = tableName;
		
		Ext.define( that.fieldPrefix + '_SelectAttrDataModel', {
			extend: 'Ext.data.Model',
			fields: []
		});
		this.ValuesAttrDataStore	= Ext.create('Ext.data.Store', {
			pageSize: 25,
			autoLoad : false,
			remoteSort: true,
			model: that.fieldPrefix + '_SelectAttrDataModel', //Reference to data model for grid
			proxy: {
				type: 'ajax', //Get data from server using Ajax
				extraParams: {
					"currentDictionaryID"	: that.dictId,
					"currentDocID": that.value,//request.objID
				},
				url : urlPrefix + '?func=kpodictionaries.GetMultiAttrData', 
				reader: {
					type: 'json',
					totalProperty: 'totalCount',
					root: 'DicrionaryGridData' //Root struct in JSON responce
				}
			},
			listeners:{
				load: function(store){
					
					var AttrValuesPanel =  Ext.getCmp( that.fieldPrefix + '_DictionaryValuesGridID' );
					var json = store.getProxy().getReader().jsonData;
					that.ValuesAttrDataStore.model.prototype.fields.removeAll();
					if( json != undefined && json.currentPrimaryKey != undefined ){
						that.primaryKey = json.currentPrimaryKey;
					}
					if( json != undefined && json.filtersData != undefined ){
						var dockedItems = AttrValuesPanel.getDockedItems();
						for ( ditem in dockedItems ){
							if( dockedItems[ditem].id == that.fieldPrefix + '_filtesValPanelID') {
								AttrValuesPanel.removeDocked( dockedItems[ditem], true );
							}
						}
						AttrValuesPanel.addDocked([{ 	xtype:'panel',
							id:that.fieldPrefix + '_filtesValPanelID',
							border:1,
							bodyPadding:'3px',
							layout:'hbox',
							autoScroll: true,
							height:50,
							bodyStyle: 'background:lightblue;',
							items: json.filtersData 
						}]);
						var fi = 0, fitems = Ext.getCmp( that.fieldPrefix + '_filtesValPanelID').items.items
						for ( fitem in fitems ) {
							if( fi < fitems.length ) {
								fitems[fitem].enableKeyEvents = true;
								fitems[fitem].initEvents();
								fitems[fitem].on('keyup',
									function( e, dom, key ){
										if( dom.getKey() == Ext.EventObject.ENTER ) {
											var pitem,
												panelItems = Ext.getCmp( that.fieldPrefix + "_filtesValPanelID").items.items;
											
											var fObj = [];
											for ( pitem in panelItems ) {
												if( panelItems[pitem].xtype == 'numberfield'
													|| panelItems[pitem].xtype == 'textfield'
													&& panelItems[pitem].value != undefined
													&& panelItems[pitem].name != '' ) {
													
													var iObj = {}, ivalue  = panelItems[pitem].value;
													iObj["name"] = panelItems[pitem].name;
													iObj["xtype"] = panelItems[pitem].xtype;
													iObj["value"] = ivalue;
													fObj.push( iObj );
												}
											}
											filtersJSONData += "]";
											ValuesAttrDataStore.getProxy().extraParams.filtersData = JSON.stringify( fObj );
											ValuesAttrDataStore.load();
										}
									}
								);
							}
							fi+=1;
						};
						Ext.getCmp( that.fieldPrefix + "_filtesValPanelID" ).insert( 0, [{
							xtype:'image', //Submit filters button
							border:0,
							src: imgModPrefix +'/img/filter-icon.png',
							margin: '5 0 0 5',
							height:15,
							width:15,
							listeners: {
								el: {
									click: function() {
										var panelItems = Ext.getCmp( that.fieldPrefix + "_filtesValPanelID").items.items;
										var pitem;
										var fObj = [];
										for ( pitem in panelItems ){
											if( panelItems[pitem].xtype == 'numberfield' || panelItems[pitem].xtype == 'textfield' && panelItems[pitem].value != undefined && panelItems[pitem].name != '' ){
												var iObj = {}, ivalue  = panelItems[pitem].value;
												
												iObj["name"] = panelItems[pitem].name;
												iObj["xtype"] = panelItems[pitem].xtype;
												iObj["value"] = ivalue;
												fObj.push( iObj );
											}
										}
										that.ValuesAttrDataStore.getProxy().extraParams.filtersData = JSON.stringify( fObj );
										that.ValuesAttrDataStore.load();
									}
								}
							}
						}, {
							xtype:'image', //Clear all filters
							border:0,
							margin: '5 0 0 5', 
							src: imgModPrefix +'/img/filter-delete-icon.png',
							height:15,
							width:15,
							listeners: {
								el: {
									click: function() {
										var panelItems = Ext.getCmp( that.fieldPrefix + "_filtesValPanelID").items.items;
										var pitem;
										for ( pitem in panelItems ) {
											if( panelItems[pitem].xtype == 'numberfield' ||
												panelItems[pitem].xtype == 'textfield' &&
												panelItems[pitem].value != undefined &&
												panelItems[pitem].name != '' ) {
												
												panelItems[pitem].setValue( undefined );
											}
										}
										that.ValuesAttrDataStore.getProxy().extraParams.filtersData = "[]";
										that.ValuesAttrDataStore.load();
									}
								}
							}
						} ] );
					}
					if( json != undefined && json.columnData != undefined ) {
						var ColumnsData = json.columnData;
						AttrValuesPanel.reconfigure( null, ColumnsData );
					}
					if( json != undefined && json.DicrionaryGridData != undefined ) {
						if( json.DicrionaryGridData.length > 0 ){
							var k = 0;
							var keys = Object.keys( json.DicrionaryGridData[0] );
							for( k = 0; k < keys.length; k++ ){
								
								that.ValuesAttrDataStore.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
							}
						}
						AttrValuesPanel.store.loadData( json.DicrionaryGridData );
					}
					if( that.addedValues ) {
						Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.ValueSavedSuccessXLATEMsg );
						that.addedValues = false;
					}
					if( that.delValues ) {
						Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.ValueDeleteSuccessXLATEMsg );
						that.delValues = false;
					}
				}
			}
		} );
		
		this.SelectAttrDataStore	= Ext.create('Ext.data.Store', {
			pageSize: 25,
			autoLoad : false,
			remoteSort: true,
			model: that.fieldPrefix + '_SelectAttrDataModel',
			proxy: {
				type: 'ajax',
				extraParams: {
					"currentDictionaryID"	: that.dictId,
					"IsAttribute"			: 1
				},
				url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryData', 
				reader: {
					type: 'json',
					totalProperty: 'totalCount',
					root: 'DicrionaryGridData'
				}
			},
			listeners:{
				load: function(store){
					var AttrPanel =  Ext.getCmp( that.fieldPrefix + '_DictionaryDetailsGridID' );
					var json = store.getProxy().getReader().jsonData;
					that.allFilteredSql = json.filteredDataSql;
					that.SelectAttrDataStore.model.prototype.fields.removeAll();
					if( json != undefined && json.currentPrimaryKey != undefined ){
						that.PrimaryKey = json.currentPrimaryKey;
					}
					if( json != undefined && json.filtersData != undefined ){
						var dockedItems = AttrPanel.getDockedItems();
						for ( ditem in dockedItems ) {
							if( dockedItems[ditem].id == that.fieldPrefix + '_filtesPanelID') {
								AttrPanel.removeDocked( dockedItems[ditem], true );
							}
						}
						AttrPanel.addDocked( [ {
							xtype:'panel',
							id:that.fieldPrefix + '_filtesPanelID',
							border:1,
							bodyPadding:'3px',
							height:50,
							layout:'hbox',
							autoScroll: true,
							bodyStyle: 'background:lightblue;',
							items: json.filtersData 
						}]);
						var fi = 0, fitems = Ext.getCmp( that.fieldPrefix + '_filtesPanelID').items.items
						for ( fitem in fitems ){
							if( fi < fitems.length ) {
								fitems[fitem].enableKeyEvents = true;
								fitems[fitem].initEvents();
								fitems[fitem].on('keyup',
									function(e, dom, key){
										if(dom.getKey( ) == Ext.EventObject.ENTER){
											var panelItems = Ext.getCmp( that.fieldPrefix + '_filtesPanelID').items.items;
											var pitem;
											var fObj = [];
											for ( pitem in panelItems ) {
												if( panelItems[pitem].xtype == 'numberfield'
													|| panelItems[pitem].xtype == 'textfield'
													&& panelItems[pitem].value != undefined
													&& panelItems[pitem].name != '' ) {
													var iObj = {}, ivalue  = panelItems[pitem].value;
													
													iObj["name"] = panelItems[pitem].name;
													iObj["xtype"] = panelItems[pitem].xtype;
													iObj["value"] = ivalue;
													fObj.push( iObj );
												}
											}
											that.SelectAttrDataStore.getProxy().extraParams.filtersData = JSON.stringify( fObj );
											that.SelectAttrDataStore.load();
										}
									}
								);
							}
							fi+=1;
						};
						Ext.getCmp( that.fieldPrefix + '_filtesPanelID' ).insert( 0, [{
							xtype:'image', //Submit filters button
							border:0,
							src: imgModPrefix +'/img/filter-icon.png',
							margin: '5 0 0 5',
							height:15,
							width:15,
							listeners: {
								el: {
									click: function() {
										var panelItems = Ext.getCmp(that.fieldPrefix + '_filtesPanelID').items.items;
										var pitem;
										var fObj = [];
										for ( pitem in panelItems ) {
											if( panelItems[pitem].xtype == 'numberfield' || panelItems[pitem].xtype == 'textfield' && panelItems[pitem].value != undefined && panelItems[pitem].name != '' ){
												var iObj = {}, ivalue  = panelItems[pitem].value;
												
												iObj["name"] = panelItems[pitem].name;
												iObj["xtype"] = panelItems[pitem].xtype;
												iObj["value"] = ivalue;
												fObj.push( iObj );
											}
										}
										that.SelectAttrDataStore.getProxy().extraParams.filtersData = JSON.stringify( fObj );
										that.SelectAttrDataStore.load();
									}
								}
							}
						}, {
							xtype:'image', //Clear all filters
							border:0,
							margin: '5 0 0 5',
							src: imgModPrefix +'/img/filter-delete-icon.png',
							height:15,
							width:15,
							listeners: {
								el: {
									click: function() {
										var panelItems = Ext.getCmp( that.fieldPrefix + '_filtesPanelID').items.items;
										var pitem;
										for ( pitem in panelItems ) {
											
											if( panelItems[pitem].xtype == 'numberfield' || panelItems[pitem].xtype == 'textfield' && panelItems[pitem].value != undefined && panelItems[pitem].name != '' ){
												panelItems[pitem].setValue( undefined );
											}
										}
										that.SelectAttrDataStore.getProxy().extraParams.filtersData = "[]";
										that.SelectAttrDataStore.load();
									}
								}
							}
						} ] );
					}
					if( json != undefined && json.columnData != undefined ){
						var ColumnsData = json.columnData;
						AttrPanel.reconfigure( null, ColumnsData );
					}
					if( json != undefined && json.DicrionaryGridData != undefined ) {
						if( json.DicrionaryGridData.length > 0 ) {
							var k = 0;
							var keys = Object.keys( json.DicrionaryGridData[0] );
							for( k = 0; k <  keys.length; k++ ){
								that.SelectAttrDataStore.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
							}
						}
						AttrPanel.store.loadData( json.DicrionaryGridData );
					}
				}
			}
		} );
		
		this.ValuesDataPanel = Ext.create('Ext.panel.Panel', {
			title: attrXLATEMsg.ValuesDataXLATEMsg + " ( " + that.attributeName + " )",
			border:0,
			items: [ {
				xtype: 'grid',
				scrollable:true,
				minHeight: 100,
				maxHeight: 200,
				margin:0,
				border:0,
				id:that.fieldPrefix + '_DictionaryValuesGridID',
				bodyStyle: 'background-color:white',
				store: that.ValuesAttrDataStore,
				columns: [], 
				selModel: new Ext.selection.CheckboxModel( {
					checkOnly:true
				} )
			} ],
			bbar: [
				'->', {
				xtype: 'pagingtoolbar',
				width:'100%',
				id: that.fieldPrefix + '_DetailsPagingTBVID',
				store: that.ValuesAttrDataStore,
				displayMsg:  "<b style='color:blue;'>" + attrXLATEMsg.recordsFromToAllXLATEMsg +'</b>',
				beforePageText: attrXLATEMsg.pageXLATEMsg,
				afterPageText : attrXLATEMsg.ofXLATEMsg,
				emptyMsg: "<b style='color:#FF7755;'>" + attrXLATEMsg.notRecordsXLATEMsg +'</b>',
				displayInfo: true
			} ]
		} );
		this.DictionaryDataPanel = Ext.create('Ext.panel.Panel', {
			title: attrXLATEMsg.DictionaryDataXLATEMsg,
			border:0,
			items: [ {
				xtype: 'grid',
				margin:0,
				border:0,
				id:that.fieldPrefix + '_DictionaryDetailsGridID',
				height: 250,
				bodyStyle: 'background-color:white',
				store: that.SelectAttrDataStore,
				columns: [],
				selModel: new Ext.selection.CheckboxModel( {
					checkOnly:true
				} ),
				listeners:{
					itemdblclick: function(dv, record, item, index, e) {
						that.addValue( record.data[ that.CurrentPrimaryKey ] )
					},
					itemclick: function(dv, record, item, index, e) {
						this.getSelectionModel().select( record.data.rownumber - 1, true );
					}
				}
			} ],
			bbar: [
				'->', {
				xtype: 'pagingtoolbar',
				width:'100%',
				id: that.fieldPrefix + '_DetailsPagingTBID',
				store: that.SelectAttrDataStore,
				displayMsg:  "<b style='color:blue;'>" + attrXLATEMsg.recordsFromToAllXLATEMsg +'</b>',
				beforePageText: attrXLATEMsg.pageXLATEMsg,
				afterPageText : attrXLATEMsg.ofXLATEMsg,
				emptyMsg: "<b style='color:#FF7755;'>" + attrXLATEMsg.notRecordsXLATEMsg +'</b>',
				displayInfo: true
			} ]
		} );
		
		this.EditAttrValueWindow = Ext.create('widget.window',{
			title: attrXLATEMsg.EditValuesTitleXLATEMsg + " ( " + this.attributeName + " )",
			icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
			autoHeight:		true,
			autoScroll:		true,
			maximizable:	false,
			bodyCls:'red',
			x:50,
			y:50,
			bodyPadding:'0px',
			bodyStyle: 'background-color:white',
			closeAction: 'hide',
			shadow:		true,
			resizable:	false,
			draggable:	true,
			closable:	true,
			modal: true,
			headerPosition: 'top',
			width: 1000,
			layout: {
				type: 'vbox',
				align: 'stretch'
			},
			items:[ that.DictionaryDataPanel, that.ValuesDataPanel ],
			listeners:{
				close: function() {
					that.reShowInitAttrValue();
				},
				hide: function() {
					that.reShowInitAttrValue();
				}
			},
			bbar: {
				id:that.fieldPrefix + '_buttonBar',
				items:[
				'->',
				{ 	xtype:'button',
					icon: imgModPrefix +'/img/systemprovided.gif',
					text: attrXLATEMsg.AddValuesXLATEMsg,
					handler:function() {
						that.addValues( that.currentVersion, that.value, that.attrCatId )
					}
				}, {xtype:'button',
					icon: imgModPrefix +'/img/delete.gif',
					text: attrXLATEMsg.DelValuesXLATEMsg,
					handler:function(){	
						var selectedRows = Ext.getCmp(that.fieldPrefix + '_DictionaryValuesGridID').getSelectionModel().getSelection();
						if( selectedRows.length == 0 ){
							Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.RecordsRowIsNotSelectXLATEMsg );
						} else {
							that.addedValuesData = [];
							that.EditAttrValueWindow.setLoading( true );
							Ext.each(selectedRows, function( rec, index ) {
								that.addedValuesData.push( rec.data[ that.CurrentPrimaryKey ] );
							});
							var savedIds = "{" + that.addedValuesData.toString() + "}";
							
							var params = {
								"func"		: "kpodictionaries.DeleteAttrMultiValue",
								"currentDictionaryID"	: that.dictId,
								"currentDocID": that.value, //request.objID
								"RecordIDS"	: savedIds,
								"objID": ( that.requestObjId ) ? that.requestObjId : 0
							};
							that.doRequest( params )
							.then( function( data ) {
								that.reShowInitAttrValue();
								that.delValues = true;
							} )
							.caught( function( err ) {
								Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
							} )
							.finally( function(){
								that.EditAttrValueWindow.setLoading( false );
								that.ValuesAttrDataStore.load();
							})
						}
					}
				}, {xtype:'button',
					icon: imgModPrefix +'/img/systemprovided.gif',
					text: attrXLATEMsg.SaveAllFilteredValuesXLATEMsg,
					handler:function(){
						Ext.MessageBox.confirm( attrXLATEMsg.WarninXLATEMsg, "You try add (" + that.SelectAttrDataStore.totalCount + ") values. Continue?", function(btn) {
							if( 'yes' === btn ) {
								that.EditAttrValueWindow.setLoading( true );
								var params = {
									"func"		: "kpodictionaries.SaveAttrMultiValue",
									"currentDictionaryID"	: that.dictId,
									"currentDocID": that.value, //request.objID
									"RecordIDS"	: "{}",
									"filtersSql": that.allFilteredSql,
									"objID": ( that.requestObjId )?that.requestObjId:0
								};
								that.doRequest( params )
								.then( function( data ) {
									that.reShowInitAttrValue();
									that.addedValues = true;
								} )
								.caught( function( err ) {
									Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
								} )
								.finally( function(){
									that.EditAttrValueWindow.setLoading( false );
									that.ValuesAttrDataStore.load();
								} )
							}
						} )
					}
				}, {xtype:'button',
					icon: imgModPrefix +'/img/delete.gif',
					text: attrXLATEMsg.deleteAllFilteredValuesXLATEMsg,
					handler:function(){
						Ext.MessageBox.confirm( attrXLATEMsg.WarninXLATEMsg, "You try delete all selected values. Continue?", function(btn) {
							if( 'yes' === btn ) {
								that.EditAttrValueWindow.setLoading( true );
								var params = {
									"func"	: "kpodictionaries.DeleteAllAttrMultiValue",
									"currentDictionaryID"	: that.dictId,
									"currentDocID"			: that.value,
									"filtersSql"			: that.allFilteredSql,
									"objID": ( that.requestObjId ) ? that.requestObjId : 0
								};
								that.doRequest( params )
								.then( function( data ) {
									that.reShowInitAttrValue();
									that.addedValues = true;
								} )
								.caught( function( err ) {
									Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
								} )
								.finally( function(){
									that.EditAttrValueWindow.setLoading( false );
									that.ValuesAttrDataStore.load();
								} )
							}
						} )
					}
				}, {xtype:'button',
					icon: '/img/upgradable.gif',
					text: attrXLATEMsg.returnHistoryDataXLATEMsg,
					handler : function() {
						that.EditAttrValueWindow.setLoading( true );
						
						var params = {
							"func"				: "kpodictionaries.returnHistoryData",
							"currentDocID"		: that.value,
							"objID"				: ( that.requestObjId ) ? that.requestObjId : 0
						};
						that.doRequest( params )
						.then( function( data ) {
							that.reShowInitAttrValue();
							that.addedValues = true;
						} )
						.caught( function( err ) {
							Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
						} )
						.finally( function(){
							that.EditAttrValueWindow.setLoading( false );
							that.ValuesAttrDataStore.load();
						} )
					}
				}
			]}
		});
		
		that.editValueWindow = function(){
			that.EditAttrValueWindow.setTitle( attrXLATEMsg.EditValuesTitleXLATEMsg + " ( " + that.attributeName + " )" );
			that.ValuesDataPanel.setTitle( attrXLATEMsg.ValuesDataXLATEMsg + " ( " + that.attributeName + " )" );
			that.DictionaryDataPanel.show();
			Ext.getCmp( that.fieldPrefix + '_buttonBar' ).show();
			that.SelectAttrDataStore.load();
			that.ValuesAttrDataStore.load();
			if( !that.EditAttrValueWindow.isVisible() ){
				that.EditAttrValueWindow.show();
				//if (that.EditAttrValueWindow['center']) {
				//	that.EditAttrValueWindow['center']();
				//}
			}
		};
		that.showValueWindow = function(){
			that.EditAttrValueWindow.setTitle( attrXLATEMsg.ValuesDataXLATEMsg + " ( " + that.attributeName + " )" );
			Ext.getCmp( that.fieldPrefix + '_buttonBar' ).hide();
			that.ValuesDataPanel.setTitle( null );
			if( that.ValuesDataPanel.getHeader() ) {
				that.ValuesDataPanel.getHeader().hide();
			}
			that.DictionaryDataPanel.hide();
			that.SelectAttrDataStore.load();
			that.ValuesAttrDataStore.load();
			if( !that.EditAttrValueWindow.isVisible() ){
				that.EditAttrValueWindow.show();
				//if (that.EditAttrValueWindow['center']) {
				//	that.EditAttrValueWindow['center']();
				//}
			}
		};
		that.getDisplayAttrValue = function(  ) {
			var headers = {
				OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
			};
			var url = urlPrefix + "/api/v2/kpodictionaries/getMDictDisplayValue";
			var data = {
					'dict_id': that.dictId,
					'dict_table': that.tableName, //required
					'pk': that.CurrentPrimaryKey, //required
					'attr_id': that.attrId,
					'cat_id': that.attrCatId,
					'page': 1,
					'limit': 2,
					'attribute_value': that.value,
					'node_ver': that.currentVersion
			};
			return that.doRequest( data, null, headers, url, 'GET' )
			.then( function( data ) {
				return data;
			} )
		};
		
		that.reShowInitAttrValue = function( addedValues ) {
			
			var params = {
				"func"		: "kpodictionaries.GetMultiAttrData",
				"currentDictionaryID"	: that.dictId,
				"currentDocID"			: that.value,
				"page":1,
				"limit":10
			};
			that.doRequest( params, 'text' )
			.then( function( data ) {
				if( data.totalCount ) {
					that.getDisplayAttrValue()
					.then( function( dValue ) {
						document.getElementById( that.fieldPrefix + '_attrCountRecords' ).innerHTML = data.totalCount.toString();
						var resData = dValue.results.data;
						var dV = resData[0] + "<br/>" + resData[1] + "<br/>...";
						document.getElementById( that.fieldPrefix + '_DictDisplayValue' ).innerHTML = dV;
					} )
					
				} else{	
					document.getElementById( that.fieldPrefix + '_attrCountRecords' ).innerHTML = '0';
					document.getElementById( that.fieldPrefix + '_DictDisplayValue' ).innerHTML = '';
				}
			} )
			.caught( function( err ) {
				Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
			} )
		};
		
		that.addValue = function( value ) {
			
				if( !value ){
					return;
				};
				var that = this;
				that.EditAttrValueWindow.setLoading( true );
				var savedIds = "{" + value.toString() + "}";
				var params = {
					"func"		: "kpodictionaries.SaveAttrMultiValue",
					"currentDictionaryID"	: that.dictId,
					"currentDocID"			: that.value,
					"RecordIDS"	: savedIds,
					"objID": ( that.requestObjId ) ? that.requestObjId : 0
				};
				that.doRequest( params )
				.then( function( data ) {
					that.reShowInitAttrValue();
					that.addedValues = true;
				} )
				.caught( function( err ) {
					Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
				} )
				.finally( function(){
					that.EditAttrValueWindow.setLoading( false );
					that.ValuesAttrDataStore.load();
				} )
		};
		
		that.addValues = function() {
			var selectedRows = Ext.getCmp(that.fieldPrefix + '_DictionaryDetailsGridID').getSelectionModel().getSelection();
			if( selectedRows.length == 0 ){
				Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.DictRowIsNotSelectXLATEMsg );
			} else {
				that.EditAttrValueWindow.setLoading( true );
				var addedValues = [];
				Ext.each(selectedRows, function(rec, index) {
					addedValues.push( rec.data[ that.CurrentPrimaryKey ] );
				});
				var savedIds = "{" + addedValues.toString() + "}";
				var params = {
					"func"		: "kpodictionaries.SaveAttrMultiValue",
					"currentDictionaryID"	: that.dictId,
					"currentDocID"			: that.value,
					"RecordIDS"	: savedIds,
					"objID": ( that.requestObjId ) ? that.requestObjId : 0
				};
				that.doRequest( params )
				.then( function( data ) {
					that.reShowInitAttrValue();
					that.addedValues = true;
				} )
				.caught( function( err ) {
					Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
				} )
				.finally( function(){
					that.EditAttrValueWindow.setLoading( false );
					that.ValuesAttrDataStore.load();
				} )
			}
		};
		
		that.doRequest = function ( params, dataType, headers, url, type ){
			if( !headers ) {
				return Promise.resolve( $.ajax({
					type: ( type ) ? type : "POST",
					url: (url) ? url: urlPrefix,
					dataType:( dataType )?dataType:'json',
					data: params
				} ) )
				.then( function( res ){
					if ( typeof res !== 'object' ){
						res = eval( '(' + res + ')' );
					}
					if( res.OK || res.ok ) {
						return res;
					} else {
						throw new Error( res.errMsg );
					}
				} )
			} else {
				return Promise.resolve( $.ajax({
					type: ( type ) ? type : "POST",
					url: (url) ? url: urlPrefix,
					dataType:( dataType ) ? dataType : 'json',
					headers: headers,
					data: params
				} ) )
				.then( function( res ){
					return res
				} )
			}
		};
		
		that.reShowInitAttrValue();
	};
	// prototype
	MDictMAVAttribute.prototype = {
		constructor: MDictMAVAttribute
	};
	// return module
	return MDictMAVAttribute;
})();