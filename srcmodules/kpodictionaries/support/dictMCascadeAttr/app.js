Ext.application( {
	name: 'KPODictionariesMCascadeAttr',
	appFolder: '../img/kpodictionaries/dictMCascadeAttr',
	models:['selectAttrDataModel'],
	stores:['valuesAttrDataStore', 'selectAttrDataStore'],
	controllers: ['main'],
	dictId:null,
	launch: function() {
		var	app = this;
		
		Ext.define('KPODictionariesMCascadeAttr', {
			enableQuickTips: true,
			constructor: function(
					isOldSchema,
					value,
					fieldPrefix,
					dictId,
					attrId,
					attrCatId,
					currentVersion,
					currentPrimaryKey,
					requestObjId,
					tableName,
					attributeName,
					primaryDicts,
					secondaryDicts ) {
				
				var that	=	this;
				this.type			= "mCascadeAttribute";
				this.attributeName	= attributeName;
				this.isOldSchema	= isOldSchema
				this.fieldPrefix	= fieldPrefix;
				this.dictId			= dictId;
				this.attrId			= attrId;
				this.attrCatId		= attrCatId;
				this.currentVersion = currentVersion;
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
				this.primaryDicts = primaryDicts;
				this.secondaryDicts = secondaryDicts;
				this.allOtherCascadeInstances = {};
				this.existsPrimaryDicts = [];
				this.existsSecondaryDicts = [];
				this.totalCount = 0;
				
				if( isOldSchema ) {
					Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, "Value of attribute ID=" + attrId + " in 'old schema'." );
				}
				
				if( !window['AllCascadeDictionariesAttributes'] ) {
					window['AllCascadeDictionariesAttributes'] = [];
				}
				window['AllCascadeDictionariesAttributes'].push( this );
				
				$(window).on('load', function() {
					var iter;
					for( iter = 0; iter < window['AllCascadeDictionariesAttributes'].length; iter++) {
						
						if( window['AllCascadeDictionariesAttributes'][iter] != that &&
							!!window['AllCascadeDictionariesAttributes'][iter]['fieldPrefix']
						) {
							var dID=window['AllCascadeDictionariesAttributes'][iter]['dictId'];
							that.allOtherCascadeInstances[ dID ] = window['AllCascadeDictionariesAttributes'][iter];
							//if( dID == that.dictId ){
							//	Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, "Several  cascade dictionaries attributes link to the same directory." );
							//}
						}
					}
					var i
					for ( i = 0; i < that.primaryDicts.length; i++ ){
						var prID = that.primaryDicts[i]['PrimaryDictID'];
						if( !prID ) continue;
						if( that.allOtherCascadeInstances[ prID.toString() ] ){
							that.primaryDicts[i]['instance'] = that.allOtherCascadeInstances[ prID.toString() ];
							that.existsPrimaryDicts.push( that.primaryDicts[ i ] )
						}
					}
					for ( i = 0; i < that.secondaryDicts.length; i++ ) {
						var seID = that.secondaryDicts[i]['SecondaryDictID'];
						if( !seID ) continue;
						if( that.allOtherCascadeInstances[ seID.toString() ] ){
							that.secondaryDicts[i]['instance'] = that.allOtherCascadeInstances[ seID.toString() ];
							that.existsSecondaryDicts.push( that.secondaryDicts[ i ] )
						}
					}
				});
				
				Ext.define( that.fieldPrefix + '_SelectAttrDataModel', {
					extend: 'Ext.data.Model',
					fields: []
				});
				this.mainController = Ext.create('KPODictionariesMCascadeAttr.controller.main', this );
				this.ValuesAttrDataStore = Ext.create('KPODictionariesMCascadeAttr.store.valuesAttrDataStore',
					this.dictId, this.fieldPrefix, this.attrId, this.attrCatId, this.currentVersion, this.value, this.isOldSchema 
				);
				this.SelectAttrDataStore = Ext.create('KPODictionariesMCascadeAttr.store.selectAttrDataStore',
						this.dictId, this.fieldPrefix, this.isOldSchema, this
				);
				
				this.ValuesDataPanel = Ext.create('Ext.panel.Panel', {
					title: attrXLATEMsg.ValuesDataXLATEMsg,
					border:0,
					items: [{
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
						} ),
						listeners:{
							itemclick: function(dv, record, item, index, e) {
								this.getSelectionModel().select( record.data.rownumber - 1, true );
							}
						}
					}],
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
					}]
				});
				this.DictionaryDataPanel = Ext.create('Ext.panel.Panel', {
					title: attrXLATEMsg.DictionaryDataXLATEMsg,
					border:0,
					enableKeyEvents:true,
					items: [ {
						xtype: 'grid',
						margin:0,
						border:0,
						enableKeyEvents:true,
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
								that.mainController.addValue( record.data[ that.CurrentPrimaryKey ] )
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
						displayMsg: "<b style='color:blue;'>" + attrXLATEMsg.recordsFromToAllXLATEMsg +'</b>',
						beforePageText: attrXLATEMsg.pageXLATEMsg,
						afterPageText : attrXLATEMsg.ofXLATEMsg,
						emptyMsg: "<b style='color:#FF7755;'>" + attrXLATEMsg.notRecordsXLATEMsg +'</b>',
						displayInfo: true
					} ]
				} );
				
				this.EditAttrValueWindow = Ext.create('widget.window',{
					title: attrXLATEMsg.EditValuesTitleXLATEMsg + " ( " + this.attributeName + " )",
					icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					x:50,
					y:50,
					bodyPadding:'0px',
					bodyStyle: 'background-color:white',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 1000,
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					items:[ that.DictionaryDataPanel, that.ValuesDataPanel ],
					listeners:{
						close: function(){
							that.mainController.reShowInitAttrValue();
						},
						hide: function(){
							that.mainController.reShowInitAttrValue();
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
								that.mainController.addValues()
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
									Ext.each(selectedRows, function(rec, index) {
										that.addedValuesData.push( rec.data[ that.CurrentPrimaryKey ] );
									});
									var savedIds = "{" + that.addedValuesData.toString() + "}";	
									
									var params = {
										"func"		: "kpodictionaries.DeleteAttrMultiValue",
										"currentDictionaryID"	: that.dictId, 
										"isOldSchema": (that.isOldSchema)?1:0,
										"currentAttrID": that.attrId,
										"currentCatID": that.attrCatId,
										"currentVersion":that.currentVersion,
										"currentDocID": that.value, //request.objID
										"RecordIDS"	: savedIds,
										"objID": ( that.requestObjId ) ? that.requestObjId : 0
									};
									that.mainController.doRequest( params )
									.then( function( data ) {
										that.mainController.valuesChanged();
										that.mainController.reShowInitAttrValue();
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
											"isOldSchema": (that.isOldSchema)?1:0,
											"currentDictionaryID"	: that.dictId,
											"currentAttrID": that.attrId,
											"currentCatID": that.attrCatId,
											"currentVersion":that.currentVersion,
											"currentDocID": that.value, //request.objID
											"RecordIDS"	: "{}",
											"filtersSql": that.allFilteredSql,
											"objID": ( that.requestObjId )?that.requestObjId:0
										};
										
										that.mainController.doRequest( params )
										.then( function( data ) {
											that.mainController.valuesChanged();
											that.mainController.reShowInitAttrValue();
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
											"isOldSchema": (that.isOldSchema)?1:0,
											"currentDictionaryID"	: that.dictId,
											"currentAttrID"			: that.attrId,
											"currentCatID"			: that.attrCatId,
											"currentVersion"		: that.currentVersion,
											"currentDocID"			: that.value,
											"filtersSql"			: that.allFilteredSql,
											"objID": ( that.requestObjId ) ? that.requestObjId : 0
										};
										that.mainController.doRequest( params )
										.then( function( data ) {
											that.mainController.valuesChanged();
											that.mainController.reShowInitAttrValue();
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
							handler:function(){	
								that.EditAttrValueWindow.setLoading( true );
								
								var params = {
									"func"				: "kpodictionaries.returnHistoryData",
									"isOldSchema"		: (that.isOldSchema)?1:0,
									"currentAttrID"		: that.attrId,
									"currentCatID"		: that.attrCatId,
									"currentVersion"	: that.currentVersion,
									"currentDocID"		: that.value,	
									"objID"				: ( that.requestObjId ) ? that.requestObjId : 0
								};
								that.mainController.doRequest( params )
								.then( function( data ) {
									that.mainController.valuesChanged();
									that.mainController.reShowInitAttrValue();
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
				this.clearValue = function() {
					this.mainController.clearValue();
				}
				this.mainController.reShowInitAttrValue();
				
				Ext.apply( this, isOldSchema,
						value,
						fieldPrefix,
						dictId,
						attrId,
						attrCatId,
						currentVersion,
						currentPrimaryKey,
						requestObjId,
						tableName );
			} //constructor
		} )
	}
} );
