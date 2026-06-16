Ext.define('KPODictionariesCascadeAttr.store.selectAttrDataStore', {
	extend: 'Ext.data.Store',
	remoteSort: true,
	pageSize: 25,
	autoLoad : false,
	remoteSort: true,
	model: 'KPODictionariesCascadeAttr.model.selectAttrDataModel',
	
	constructor: function( dictId, fieldPrefix ) {
		this.dictId = dictId;
		this.fieldPrefix = fieldPrefix;
		this.proxy = {
			type: 'ajax',
			extraParams: {
				"currentDictionaryID"	: this.dictId,
				"IsAttribute"			: 1
			},
			url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryData',
			reader: {
				type: 'json',
				totalProperty: 'totalCount',
				root: 'DicrionaryGridData'
			}
		}
		this.callParent(arguments);
	},
	listeners: {
		load: function(store) {
			var self = this;
			var generateRequestWithFilters = function() {
				this.panelItems = Ext.getCmp( self.fieldPrefix + '_filtesPanelID' ).items.items;
				var pitem, filtersJSON =[];
				for ( pitem in this.panelItems ) {
					if( this.panelItems[pitem].xtype == 'numberfield'
						|| this.panelItems[pitem].xtype == 'textfield'
						|| this.panelItems[pitem].xtype == 'datefield'
						&& this.panelItems[pitem].value != undefined
						&& this.panelItems[pitem].name != '' ) {
						
						var ivalue  = this.panelItems[pitem].value;
						var fObj = {}
						fObj.name = this.panelItems[pitem].name;
						fObj.xtype = this.panelItems[pitem].xtype;
						if( panelItems[pitem].xtype == 'datefield' ) {
							fObj.value = ( ivalue ) ? Ext.Date.format(ivalue, 'Y-m-d'):null;
						} else {
							if(  panelItems[pitem].xtype == 'numberfield' && ( ivalue || ivalue === 0 ) ) {
								fObj.value = ivalue.toString();
							} else {
								fObj.value = ( ivalue ) ? ivalue.toString():null;
							}
						}
						filtersJSON.push( fObj );
					}
				}
				self.getProxy().extraParams.filtersData = JSON.stringify( filtersJSON );
				self.load();
			};
			this.attrPanel =  Ext.getCmp( this.fieldPrefix + '_DictionaryDetailsGridID' );
			var json = store.getProxy().getReader().jsonData;
			this.model.prototype.fields.removeAll();
			if( json != undefined && json.currentPrimaryKey != undefined ){
				this.primaryKey = json.currentPrimaryKey;
			}
			if( json != undefined && json.filtersData != undefined ){
				this.dockedItems = this.attrPanel.getDockedItems();
				for ( ditem in this.dockedItems ) {
					if( this.dockedItems[ ditem ].id == this.fieldPrefix + '_filtesPanelID') {
						this.attrPanel.removeDocked( this.dockedItems[ ditem ], true );
					}
				}
				this.attrPanel.addDocked([{ 	xtype:'panel',
					id:this.fieldPrefix + '_filtesPanelID',
					border:1,
					bodyPadding:'3px',
					layout:'hbox',
					height:50,
					autoScroll: true,
					bodyStyle: 'background:lightblue;',
					items: json.filtersData 
				}]);
				
				var fi = 0, fitem;
				this.fitems = Ext.getCmp( this.fieldPrefix + '_filtesPanelID').items.items;
				for ( fitem in this.fitems ) {
					if( fi < this.fitems.length ) {
						this.fitems[fitem].enableKeyEvents = true;
						this.fitems[fitem].initEvents();
						this.fitems[fitem].on('select', function(e, dom, key) {
							generateRequestWithFilters();
						} );
						this.fitems[fitem].on('keyup', function(e, dom, key){
							if( dom.getKey( ) == Ext.EventObject.ENTER ) {
								generateRequestWithFilters();
							}
						});
					}
					fi+=1;
				};
				Ext.getCmp( this.fieldPrefix + '_filtesPanelID' ).insert( 0, [{
					xtype:'image', //Submit filters button
					border:0,
					src: imgModPrefix +'/img/filter-icon.png',
					margin: '5 0 0 5',
					height:15,
					width:15,
					listeners: {
						el: {
							click: function() {
								generateRequestWithFilters();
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
						el: {
							click: function() {
								var panelItems = Ext.getCmp( self.fieldPrefix + '_filtesPanelID').items.items;
								var pitem, i = 0;
								var filtersJSONData = "[";
								for ( pitem in panelItems ) {
									if( panelItems[pitem].xtype == 'numberfield' 
										|| panelItems[pitem].xtype == 'textfield' 
										&& panelItems[pitem].value != undefined 
										&& panelItems[pitem].name != '' ) {
										panelItems[pitem].setValue( undefined );
									}
								}
								filtersJSONData += "]";
								self.getProxy().extraParams.filtersData = filtersJSONData;
								self.load();
							}
						}
					}
				}]);
			}
			
			if( json != undefined && json.columnData != undefined ){
				var ColumnsData = json.columnData;
				this.attrPanel.reconfigure( null, ColumnsData );
			};
			if( json != undefined && json.DicrionaryGridData != undefined ){
				if( json.DicrionaryGridData.length > 0 ){
					var k = 0;
					var keys = Object.keys( json.DicrionaryGridData[0] );
					for( k = 0; k < keys.length; k++ ){
						this.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
					}
				}
				this.loadData( json.DicrionaryGridData );
			}
		}
	}
} );