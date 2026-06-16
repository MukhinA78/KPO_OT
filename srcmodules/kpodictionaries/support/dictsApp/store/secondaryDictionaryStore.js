Ext.define('KPODictionaries.store.secondaryDictionaryStore', {
	extend: 'Ext.data.Store',
	//autoLoad : true,
	remoteSort: true,
	model: 'KPODictionaries.model.currentDictionaryDataModel', //Reference to data model for grid
	proxy: {
		type: 'ajax', //Get data from server using Ajax
		extraParams: (KPODictionaries.app)?KPODictionaries.app.currentDictExtraParams:{},
		url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryData', //Define server side request handler that return data
		reader: {
			type: 'json',
			totalProperty: 'totalCount',
			root: 'DicrionaryGridData' //Root struct in JSON responce
		}
	},
	listeners: {
		load: function(store){
			//store.seDataWin;
			//store.seGrPanel;
			var generateRequestWithFilters = function( pan ){
				var panelItems = pan.items.items;
				var pitem, filtersJSON = [];
				for ( pitem in panelItems ){
					if( panelItems[pitem].xtype == 'numberfield' ||
						panelItems[pitem].xtype == 'textfield' ||
						panelItems[pitem].xtype == 'datefield' && panelItems[pitem].value != undefined && panelItems[pitem].name != '' ) {
						var ivalue  = panelItems[pitem].value;
						var fObj = {};
						fObj.name = panelItems[pitem].name;
						fObj.xtype = panelItems[pitem].xtype;
						if( panelItems[pitem].xtype == 'datefield' ) {
							fObj.value = ( ivalue ) ? Ext.Date.format(ivalue, 'Y-m-d'):null;
						} else {
							fObj.value = ( ivalue ) ? ivalue.toString():null;
						}
						filtersJSON.push( fObj );
					}
				}
				store.getProxy().extraParams.filtersData = JSON.stringify( filtersJSON );
				store.load();
			};
			var json = store.getProxy().getReader().jsonData;
			store.model.prototype.fields.removeAll();
			if( json != undefined && json.filtersData != undefined ){
				var dockedItems = store.seGrPanel.getDockedItems();
				for ( ditem in dockedItems ){
					if( dockedItems[ditem].xtype=="panel"){
						store.seGrPanel.removeDocked( dockedItems[ditem], true );
					}
				};
				var i;
				
				store._filtersPanel = Ext.create('Ext.Panel', {
					border:1,
					bodyPadding:'3px',
					layout:'hbox', 
					autoScroll: true,
					bodyStyle: 'background:lightblue;',
					items: json.filtersData
				} );
				for( i = 0; i < store._filtersPanel.items.items.length; i++ ){
					store._filtersPanel.items.items[i]['_filtersPanel'] = store._filtersPanel;
				}
				store.seGrPanel.addDocked([ store._filtersPanel ] );
				if( json != undefined && json.currentPrimaryKey != undefined ){
					store['currentPrimaryKey'] = json.currentPrimaryKey;
				}
				var fi = 0, fitems = store._filtersPanel.items.items;
				for ( fitem in fitems ){
					if( fi < fitems.length ){
						
						fitems[fitem].enableKeyEvents = true;
						fitems[fitem].initEvents();
						fitems[fitem].on('select', function(e, dom, key) {
							generateRequestWithFilters( store._filtersPanel );
						} );
						fitems[fitem].on('keyup',
							function(e, dom, key){
								if(dom.getKey( ) == Ext.EventObject.ENTER){
									generateRequestWithFilters( store._filtersPanel );
								}
							}
						);
					}
					fi+=1;
				};
				store._filtersPanel.add([{
					xtype:'image', //Submit filters button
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
								generateRequestWithFilters( store._filtersPanel );
							}
						}
					}
				},{
					xtype:'image', //Clear all filters
					border:0,
					margin: '5 0 0 5',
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
								var panelItems = store._filtersPanel.items.items;
								var pitem, i = 0;
								var filtersJSONData = "[";
								for ( pitem in panelItems ){
									if( panelItems[pitem].xtype == 'numberfield' || panelItems[pitem].xtype == 'textfield' && panelItems[pitem].value != undefined && panelItems[pitem].name != '' ){
										panelItems[pitem].setValue( undefined );
									}
								}
								filtersJSONData += "]";
								store.getProxy().extraParams.filtersData = filtersJSONData;
								store.load();
							}
						}
					}
				}]);
				store._filtersPanel.doLayout();
			}
			
			if( json != undefined && json.columnData != undefined ){
				currentColumnsData = json.columnData;
				if( json.isMainCascadDict ) {
					// add action column for show linked cascad data
					currentColumnsData.push({
						xtype : 'actioncolumn',
						header : '',
						width : 50,
						align : 'center',
						items : [
							{
								icon: imgModPrefix +'/img/cascad.png',
								tooltip : 'Show cascading data',
								handler : function (grid, rowIndex, colIndex, item, e, record) {
									
									var dictID = store.getProxy().extraParams.currentDictionaryID;
									KPODictionaries.app.cascadController.showLinkedCascadData( dictID, record.data[ store[ 'currentPrimaryKey' ] ] );
								}
							}
						]
					});
				};
				store.seGrPanel.reconfigure( null, currentColumnsData );
			}
			if( json != undefined && json.DicrionaryGridData != undefined ){
				if( json.DicrionaryGridData.length > 0 ){
					// Получаем все ключи вместе с первичным ключём
					var k = 0;
					var keys = Object.keys( json.DicrionaryGridData[0] );
					
					for( k = 0; k <  keys.length; k++ ){
						store.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
					}
				}
				store.loadData( json.DicrionaryGridData );
			}
			
			store.seGrPanel.getView().refresh();
		}
	}
});