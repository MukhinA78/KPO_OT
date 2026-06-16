 Ext.define('KPODictionaries.store.currentDictionaryStore', {
	extend: 'Ext.data.Store',
	//autoLoad : true,
	remoteSort: true,
	model: 'KPODictionaries.model.currentDictionaryDataModel', //Reference to data model for grid
	pageSize: 50,
	proxy: {
		type: 'ajax', //Get data from server using Ajax
		extraParams: ( KPODictionaries.app ) ? KPODictionaries.app.currentDictExtraParams : {},
		url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryData', //Define server side request handler that return data
		reader: {
			type: 'json',
			totalProperty: 'totalCount',
			root: 'DicrionaryGridData' //Root struct in JSON responce
		}
	},
	listeners: {
		load: function( store ) {
			
			var generateRequestWithFilters = function(){
				var panelItems = Ext.getCmp( "filtesPanelID").items.items;
				var pitem, filtersJSON = [];
				for ( pitem in panelItems ) {
					if( panelItems[pitem].xtype == 'numberfield' ||
						panelItems[pitem].xtype == 'textfield' ||
						panelItems[pitem].xtype == 'datefield' &&
						panelItems[pitem].value != undefined &&
						panelItems[pitem].name != '' ) {
						
						var ivalue = panelItems[pitem].value;
						var fObj = {};
						fObj.name = panelItems[pitem].name;
						fObj.xtype = panelItems[pitem].xtype;
						if( panelItems[pitem].xtype == 'datefield' ) {
							fObj.value = ( ivalue ) ? Ext.Date.format(ivalue, 'Y-m-d'):null;
						} else {
							if( panelItems[pitem].xtype == 'numberfield' && ( ivalue || ivalue === 0 ) ) {
								fObj.value = ivalue.toString();
							} else {
								fObj.value = ( ivalue ) ? ivalue.toString() : null;
							}
						}
						filtersJSON.push( fObj );
					}
				}
				KPODictionaries.app.currentDictionaryStore.getProxy().extraParams.filtersData = JSON.stringify( filtersJSON );
				KPODictionaries.app.currentDictionaryStore.load();
			};
			var json = store.getProxy().getReader().jsonData;
			
			KPODictionaries.app.permissions = json.permissions;
			Ext.getCmp( 'DictionaryActionsButton' ).setVisible( !!KPODictionaries.app.isAdmin );
			Ext.getCmp( 'AddRecordButton' ).setVisible( !!KPODictionaries.app.permissions.addDel );
			Ext.getCmp( 'DeleteRecordButton' ).setVisible( !!KPODictionaries.app.permissions.addDel );
			Ext.getCmp( 'ModifyRecordButton' ).setVisible( !!KPODictionaries.app.permissions.modify );
			
			KPODictionaries.app.currentDictionaryStore.model.prototype.fields.removeAll();
			if( json != undefined && json.filtersData != undefined ) {
				
				var dockedItems = KPODictionaries.app.dictPanel.getDockedItems();
				for ( ditem in dockedItems ) {
					
					if( dockedItems[ditem].id == 'filtesPanelID') {
						
						KPODictionaries.app.dictPanel.removeDocked( dockedItems[ditem], true );
					}
				};
				KPODictionaries.app.dictPanel.addDocked( [ {
					xtype:'panel',
					id:'filtesPanelID',
					border:1,
					bodyPadding:'3px',
					layout:'hbox', 
					autoScroll: true,
					bodyStyle	:	'background:lightblue;min-height:50px;overflow-y: hidden;',
					items: json.filtersData
				} ] );
				
				var fi = 0, fitems = Ext.getCmp( 'filtesPanelID').items.items;
				for ( fitem in fitems ) {
					if( fi < fitems.length ) {
						
						fitems[fitem].enableKeyEvents = true;
						fitems[fitem].initEvents();
						fitems[fitem].on('select', function(e, dom, key) {
							generateRequestWithFilters();
						} );
						fitems[fitem].on( 'keyup',
							function( e, dom, key ) {
								if( dom.getKey() == Ext.EventObject.ENTER ) {
									generateRequestWithFilters();
								}
							}
						);
					}
					fi += 1;
				};
				Ext.getCmp( "filtesPanelID").add( [ {
					xtype:'image', //Submit filters button
					id:'submitFiltersButton',
					border:0,
					src: imgModPrefix +'/img/filter-icon.png',
					tooltip: dictsTr.RunFiltersXLATEMsg,
					margin: '5 0 0 5', 
					height:15,
					width:15,
					listeners: {
						afterrender: function(c) {
							Ext.create('Ext.tip.ToolTip', {
								target: c.getEl(),
								html: dictsTr.RunFiltersXLATEMsg
							});
						},
						el: {
							click: function() {
								generateRequestWithFilters();
							}
						}
					}
				}, {
					xtype:'image', //Clear all filters
					border:0,
					margin: '5 0 0 5',
					id:'clearFiltersButton',
					src: imgModPrefix +'/img/filter-delete-icon.png',
					height:15,
					width:15,
					listeners: {
						afterrender: function(c) {
							Ext.create('Ext.tip.ToolTip', {
								target: c.getEl(),
								html: dictsTr.DropFiltersXLATEMsg
							});
						},
						el: {
							click: function() {
								var panelItems = Ext.getCmp( "filtesPanelID").items.items;
								var pitem, i = 0;;
								var filtersJSONData = "[";
								for ( pitem in panelItems ){
									if( panelItems[pitem].xtype == 'numberfield' || panelItems[pitem].xtype == 'textfield' && panelItems[pitem].value != undefined && panelItems[pitem].name != '' ) {
										
										panelItems[pitem].setValue( undefined );
									}
								}
								filtersJSONData += "]";
								KPODictionaries.app.currentDictionaryStore.getProxy().extraParams.filtersData = filtersJSONData;
								KPODictionaries.app.currentDictionaryStore.load();
							}
						}
					}
				} ] );
				KPODictionaries.app.dictPanel.doLayout();
			}
			if( json != undefined && json.currentPrimaryKey != undefined ) {
				KPODictionaries.app.currentPrimaryKey = json.currentPrimaryKey;
			}
			if( json != undefined && json.columnData != undefined ) {
				currentColumnsData = json.columnData;
				if( json.isMainCascadDict ) {
					// add action column for show linked cascad data
					currentColumnsData.push( {
						xtype : 'actioncolumn',
						header : '',
						width : 50,
						align : 'center',
						items : [ {
							icon: imgModPrefix +'/img/cascad.png',
							tooltip : 'Show cascading data',
							handler : function ( grid, rowIndex, colIndex, item, e, record ) {
								var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection(),
									dictID = selectedRow[0].data.ID;
								KPODictionaries.app.cascadController.showLinkedCascadData( dictID, record.data[KPODictionaries.app.currentPrimaryKey] );
							}
						} ]
					});
				};
				
				// add action column for edit record permission
				
				var i;
				var columnExist = false;
				for ( i = 0; i <  json.columnData.length; i++ ){
					if (json.columnData[i].xtype == "actioncolumn"){
						columnExist = true
					}
				}
				
				if ( !columnExist ) {
					currentColumnsData.push( {
						xtype : 'actioncolumn',
						header : '',
						width : 50,
						align : 'center',
						items : [
							{
								icon: imgModPrefix +'/img/lock.png',
								tooltip : 'Set permissions',
								handler : function ( grid, rowIndex, colIndex, item, e, record ) {
									
									var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection()
										,editDictName = selectedRow[0].data[ 'DisplayName_' + CurrentLocale ]
										,editDictID = selectedRow[0].data.ID
										,recordID = record.data[ KPODictionaries.app.currentPrimaryKey ];
										
									KPODictionaries.app.EditRecordPermissionsWindow.editDictName = editDictName;
									KPODictionaries.app.EditRecordPermissionsWindow.editDictID = editDictID;
									KPODictionaries.app.EditRecordPermissionsWindow.dictPK = KPODictionaries.app.currentPrimaryKey;
									KPODictionaries.app.EditRecordPermissionsWindow.recordID = recordID;
									
									KPODictionaries.app.permissionsStore.getProxy().extraParams = {
										"dictID": editDictID,
										"recordID": recordID
									};
									KPODictionaries.app.permissionsStore.load();
									
									KPODictionaries.app.EditRecordPermissionsWindow.setTitle( "Edit permission for record: " + recordID + " in dictionary: \"" + editDictName + "\"");
									KPODictionaries.app.EditRecordPermissionsWindow.show();
								}
							}
						]
					});
				}
				KPODictionaries.app.dictPanel.reconfigure( null, currentColumnsData );
			}
			if( json != undefined && json.DicrionaryGridData != undefined ) {
				if( json.DicrionaryGridData.length > 0 ){
					// Получаем все ключи вместе с первичным ключём
					var k = 0;
					var keys = Object.keys( json.DicrionaryGridData[0] );
					/*
					var keys = new Array();
					for( k = 0; k <  json.columnData.length; k++ ){
						keys.push( json.columnData[k].dataIndex );
					}
					*/
					for( k = 0; k <  keys.length; k++ ){
						KPODictionaries.app.currentDictionaryStore.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
					}
				}
				KPODictionaries.app.dictPanel.store.loadData( json.DicrionaryGridData );
			}
			/*
			if( json != undefined && json.DicrionaryGridData != undefined ){
				if( json.DicrionaryGridData.length > 0 ){
					// Получаем все ключи вместе с первичным ключём
					var k = 0;
					var keys = Object.keys( json.DicrionaryGridData[0] );
					for( k = 0; k <  keys.length; k++ ){
						that.selectAttrDataStore.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
					}
				}
				that.selectAttrDataStore.loadData( json.DicrionaryGridData );
			}
			*/
			
			KPODictionaries.app.dictPanel.getView().refresh();
		}
	}
});