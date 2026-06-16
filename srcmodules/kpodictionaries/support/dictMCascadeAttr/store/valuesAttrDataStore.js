Ext.define('KPODictionariesMCascadeAttr.store.valuesAttrDataStore', {
	extend: 'Ext.data.Store',
	pageSize: 25,
	autoLoad : false,
	remoteSort: true,
	model: 'KPODictionariesMCascadeAttr.model.selectAttrDataModel',
	constructor: function( dictId, fieldPrefix, attrId, attrCatId, currentVersion, value, isOldSchema ) {
		//var that = this;
		this.dictId = dictId;
		this.fieldPrefix = fieldPrefix;
		this.isOldSchema = isOldSchema;
		this.attrId = attrId;
		this.attrCatId = attrCatId;
		this.currentVersion = currentVersion;
		this.value = value;
		this.proxy = {
			type: 'ajax', //Get data from server using Ajax
			extraParams: {
				"currentDictionaryID"	: this.dictId,
				"isOldSchema": (this.isOldSchema)?1:0,
				"currentAttrID": this.attrId,
				"currentCatID": this.attrCatId,
				"currentVersion":this.currentVersion,
				"currentDocID": this.value,//request.objID
			},
			url : urlPrefix + '?func=kpodictionaries.GetMultiAttrData', 
			reader: {
				type: 'json',
				totalProperty: 'totalCount',
				root: 'DicrionaryGridData' //Root struct in JSON responce
			}
		}
		this.callParent(arguments);
	},
	listeners: {
		load: function(store) {
			
			var AttrValuesPanel = Ext.getCmp( this.fieldPrefix + '_DictionaryValuesGridID' );
			var json = store.getProxy().getReader().jsonData;
			this.model.prototype.fields.removeAll();
			if( json != undefined && json.currentPrimaryKey != undefined ){
				this.primaryKey = json.currentPrimaryKey;
			}
			if( json != undefined && json.filtersData != undefined ){
				var dockedItems = AttrValuesPanel.getDockedItems();
				for ( ditem in dockedItems ){
					if( dockedItems[ditem].id == this.fieldPrefix + '_filtesValPanelID') {
						AttrValuesPanel.removeDocked( dockedItems[ditem], true );
					}
				}
				AttrValuesPanel.addDocked( [ { xtype:'panel',
					id:this.fieldPrefix + '_filtesValPanelID',
					border:1,
					bodyPadding:'3px',
					layout:'hbox',
					height:50,
					autoScroll: true,
					bodyStyle: 'background:lightblue;',
					items: json.filtersData
				} ] );
				var fitem, that = this, fi = 0, fitems = Ext.getCmp( this.fieldPrefix + '_filtesValPanelID' ).items.items;
				for ( fitem in fitems ) {
					if( fi < fitems.length ) {
						
						fitems[fitem].enableKeyEvents = true;
						fitems[fitem].initEvents();
						fitems[fitem].on('keyup',
							function( e, dom, key ){
								
								if(dom.getKey( ) == Ext.EventObject.ENTER){
									
									var panelItems = Ext.getCmp( that.fieldPrefix + "_filtesValPanelID").items.items;
									var pitem, fObj = [];
									for ( pitem in panelItems ) {
										if( panelItems[pitem].xtype == 'numberfield'
											|| panelItems[pitem].xtype == 'textfield'
											&& panelItems[pitem].value != undefined
											&& panelItems[pitem].name != '' ) {
											
											var iObj = {}, ivalue = panelItems[pitem].value;
											iObj["name"] = panelItems[pitem].name;
											iObj["xtype"] = panelItems[pitem].xtype;
											iObj["value"] = ivalue;
											fObj.push( iObj );
										}
									}
									that.getProxy().extraParams.filtersData = JSON.stringify( fObj );
									that.load();
								}
							}
						);
					}
					fi+=1;
				};
				Ext.getCmp( this.fieldPrefix + "_filtesValPanelID" ).insert(0, [{
					xtype:'image', //Submit filters button
					border:0,
					src: imgModPrefix +'/img/filter-icon.png',
					margin: '5 0 0 5', 
					height:15,
					width:15,
					listeners: {
						el: {
							that:this,
							click: function() {
								var that = this.$cache.events.that[0].fn;
								var panelItems = Ext.getCmp( that.fieldPrefix + "_filtesValPanelID").items.items;
								var pitem, fObj = [];
								for ( pitem in panelItems ) {
									if( panelItems[pitem].xtype == 'numberfield' ||
										panelItems[pitem].xtype == 'textfield' &&
										panelItems[pitem].value != undefined &&
										panelItems[pitem].name != '' ) {
										
										var iObj = {}, ivalue = panelItems[pitem].value;
										iObj["name"] = panelItems[pitem].name;
										iObj["xtype"] = panelItems[pitem].xtype;
										iObj["value"] = ivalue;
										fObj.push( iObj );
									}
								}
								that.getProxy().extraParams.filtersData = JSON.stringify( fObj );
								that.load();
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
							that:this,
							click: function() {
								var that = this.$cache.events.that[0].fn;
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
								that.getProxy().extraParams.filtersData = "[]";
								that.load();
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
				if( json.DicrionaryGridData.length > 0 ) {
					var k = 0;
					var keys = Object.keys( json.DicrionaryGridData[0] );
					for( k = 0; k <  keys.length; k++ ) {
						
						this.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
					}
				}
				AttrValuesPanel.store.loadData( json.DicrionaryGridData );
			}
			if( this.addedValues ) {
				Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.ValueSavedSuccessXLATEMsg );
				this.addedValues = false;
			}
			if( this.delValues ) {
				Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.ValueDeleteSuccessXLATEMsg );
				this.delValues = false;
			}
		}
	}
} )