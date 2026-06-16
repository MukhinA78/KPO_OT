Ext.application({
	name: 'KPODictionariesCascadeAttr',
	appFolder: '../img/kpodictionaries/dictCascadeAttr',
	models:['selectAttrDataModel', 'editSysReferenceAttrDataModel'],
	stores:['selectAttrDataStore', 'editSysReferenceAttrDataStore'],
	controllers: ['main'],
	dictId:null,
	launch: function() {
		var	app = this;
		this.mainController = this.getController('main');
		Ext.define('KPODictionariesCascadeAttr', {
			enableQuickTips: true,
			constructor: function(	fieldPrefix,
									dictId,
									DictionaryTableName,
									CurrentPrimaryKey,
									readonly,
									displayValue,
									isEditMode,
									TableFieldName,
									attributeName,
									img,
									primaryDicts,
									secondaryDicts ) {
				
				var that					= this;
				this.type					= "cascadeAttribute";
				this.attributeName			= attributeName;
				this.fieldPrefix			= fieldPrefix;
				this.dictId					= dictId;
				this.DictionaryTableName	= DictionaryTableName;
				this.CurrentPrimaryKey		= CurrentPrimaryKey;
				this.primaryKey				= null;
				this.displayValue			= displayValue;
				this.isEditMode				= isEditMode;
				this.TableFieldName			= TableFieldName;
				this.primaryDicts = primaryDicts;
				this.secondaryDicts = secondaryDicts;
				this.allOtherCascadeInstances = {};
				this.existsPrimaryDicts = [];
				this.existsSecondaryDicts = [];
				
				Ext.tip.QuickTipManager.init();
				
				if( !window['AllCascadeDictionariesAttributes'] ) {
					window['AllCascadeDictionariesAttributes'] = [];
				}
				window['AllCascadeDictionariesAttributes'].push( this );
				
				$(window).on('load', function() {
					var iter=0;
					for( iter = 0; iter < window['AllCascadeDictionariesAttributes'].length; iter++) {
					//for ( iter in window['AllCascadeDictionariesAttributes'] ){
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
					for ( i = 0; i < that.secondaryDicts.length; i++ ){
						var seID = that.secondaryDicts[i]['SecondaryDictID'];
						if( !seID ) continue;
						if( that.allOtherCascadeInstances[ seID.toString() ] ){
							that.secondaryDicts[i]['instance'] = that.allOtherCascadeInstances[ seID.toString() ];
							that.existsSecondaryDicts.push( that.secondaryDicts[ i ] )
						}
					}
				});
				
				this.selectAttrDataStore = Ext.create('KPODictionariesCascadeAttr.store.selectAttrDataStore', dictId, fieldPrefix );
				
				this.EditRecordToDictionary = function( DictID, DictTableName, actionType, pk, pkValue, selectRecord ){
					var params = {
						"func"			: "kpodictionaries.GetDictionaryFields",
						"DictID"		: DictID,
						"DictTableName" : DictTableName,
						"pk"			: pk,
						"pkValue"		: pkValue
					};
					that.doRequest( params )
					.then( function( data ) {
						app.mainController.showDictAttrsForm( DictID, data, actionType, pk, pkValue, selectRecord, app, that );
					} )
					.caught( function( err ) {
						Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
					} )
				};
				
				this.doEditRow = function( row ) {
					if ( row.length > 0 ) {
						that.EditRecordToDictionary( that.dictId, that.DictionaryTableName, 'update', this.CurrentPrimaryKey, row[0].data[ this.CurrentPrimaryKey ], row );	
					} else {
						Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.DictRowIsNotSelectXLATEMsg );
					}
				};
				
				this.doAddRow = function() {
					that.EditRecordToDictionary( that.dictId, that.DictionaryTableName, 'add', undefined, undefined );	
				};
				
				this.doDeleteRow = function( row ) {
					if ( row.length > 0 ){
						var DictID = row[0].data.ID;
						Ext.Msg.confirm( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.DeleteCurrentDictionaryOfDictionaryXLATEMsg, function(btn){
							if( btn === 'yes' ) {
								var params = {
									"func"				: "kpodictionaries.DeleteRecordOfDictionary",
									"RecordID"			: row[0].data[ this.CurrentPrimaryKey ],
									"DictTableName"		: that.DictionaryTableName,
									"PrimaryKeyname"	: this.CurrentPrimaryKey
								};
								that.doRequest( params )
								.then( function( data ) {
									Ext.Msg.show({
											title	:	attrXLATEMsg.WarninXLATEMsg,
											msg		:	"<div style='height:50px;'>"+attrXLATEMsg.DictionaryOfRecordDeleteSuccessXLATEMsg+"</div>",
											buttons	:	Ext.Msg.OK
										});
									that.selectAttrDataStore.load();
								} )
								.caught( function( err ) {
									Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
								} )
							}
						});
					} else {
						Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.DictRowIsNotSelectXLATEMsg );
					}
				};
				
				this.doSelectRow = function( row ) {
					var params = {
						"func"					: "kpodictionaries.GetAttrDisplayValue",
						"currentDictionaryID"	: (that.dictId)?that.dictId:-1,
						"DictionaryTableName"	: that.DictionaryTableName,
						"CurrentPrimaryKey"		: this.CurrentPrimaryKey,
						"RecordID"				: row[0].data[ this.CurrentPrimaryKey ],//record.get( that.primaryKey )
						"TableFieldName"		: that.TableFieldName
					};
					that.doRequest( params )
					.then( function( data ) {
						$( '#' + that.fieldPrefix + '_attrDisplayValue' ).html( data.value.replace(/\\n/g,'</br>') );
						$( '#' + that.fieldPrefix ).val( data.RecordID );
						that.displayValue = data.RecordID;
						$('#' + that.fieldPrefix ).trigger('change');
						that.selectValueDictionaryWindow.close();
					} )
					.caught( function( err ) {
						Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, err.message );
					} )
				};
				
				this.selectValueDictionaryWindow = Ext.create('widget.window',{
					
					title: attrXLATEMsg.SelectRecordXLATEMsg + " ( " + this.attributeName + " )",
					icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
					autoHeight: true,
					autoScroll: true,
					maximizable: false,
					bodyCls:'red',
					x:50,
					y:50,
					bodyPadding:'0px',
					bodyStyle: 'background-color:white;',
					closeAction: 'hide',
					shadow: true,
					resizable: false,
					draggable: true,
					closable:  true,
					modal: true,
					headerPosition: 'top',
					width: 1100,	
					style:'position:fixed; right:0;bottom:0;',
					layout: {
						type: 'vbox',
						align: 'stretch'
					},
					items: [{
						xtype: 'grid',
						margin:0,
						border:0,
						id:that.fieldPrefix +'_DictionaryDetailsGridID',
						height: 500,
						bodyStyle: 'background-color:white',
						store: that.selectAttrDataStore,
						columns: [],
						listeners: {
							itemdblclick: function( dv, record, item, index, e ) {
								var selectedRow = Ext.getCmp( that.fieldPrefix +'_DictionaryDetailsGridID' ).getSelectionModel().getSelection();
								that.doSelectRow( selectedRow );
							}
						}
					}],
					bbar: [
					{	xtype:'button',
						icon: imgModPrefix +'/img/systemprovided.gif',
						text: attrXLATEMsg.SelectRecordXLATEMsg + " ( " + this.attributeName + " )",
						tooltip: attrXLATEMsg.SelectRecordXLATEMsg + " ( " + this.attributeName + " )",
						handler:function(){
							var selectedRow = Ext.getCmp( that.fieldPrefix +'_DictionaryDetailsGridID' ).getSelectionModel().getSelection();
							if( selectedRow && selectedRow.length > 0 ) {
								that.doSelectRow( selectedRow );
							}
						}
					}, {
						xtype:'button',
						icon	:	imgModPrefix +'/img/edit.gif',
						//text: attrXLATEMsg.editlRecordDataXLATEMsg,
						tooltip	:	attrXLATEMsg.editlRecordDataXLATEMsg,
						hidden	:	!that.isEditMode,
						handler	:	function() {
							var selectedRow = Ext.getCmp( that.fieldPrefix +'_DictionaryDetailsGridID' ).getSelectionModel().getSelection();
							that.doEditRow( selectedRow );
						}
					}, {
						xtype	:	'button',
						icon	:	imgModPrefix +'/img/delete.gif',
						//text: attrXLATEMsg.delRecordDataXLATEMsg,
						tooltip	:	attrXLATEMsg.delRecordDataXLATEMsg,
						hidden	:	true,//!that.isEditMode,
						handler	:	function(){
							var selectedRow = Ext.getCmp( that.fieldPrefix +'_DictionaryDetailsGridID' ).getSelectionModel().getSelection();
							that.doDeleteRow( selectedRow );
						}
					},{
						xtype	:	'button',
						icon	:	imgModPrefix +'/img/add.gif',
						//text: attrXLATEMsg.AddRecordDataXLATEMsg,
						tooltip	:	attrXLATEMsg.AddRecordDataXLATEMsg,
						hidden	:	!that.isEditMode,
						handler	:	function(){
							that.doAddRow();
						}
					},'->', {
						xtype: 'pagingtoolbar',
						id: that.fieldPrefix + '_DetailsPagingTBID',
						store: that.selectAttrDataStore,
						displayMsg:  "<b style='color:blue;'>" + attrXLATEMsg.recordsFromToAllXLATEMsg +'</b>',
						beforePageText: attrXLATEMsg.pageXLATEMsg,
						afterPageText : attrXLATEMsg.ofXLATEMsg,
						emptyMsg: "<b style='color:#FF7755;'>" + attrXLATEMsg.notRecordsXLATEMsg +'</b>',
						displayInfo: true
					}]
				});
				
				this.doRequest = function ( params ){
					return Promise.resolve( $.ajax({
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
				};
				
				if( !readonly ) {
					this.ls_store = Ext.create('Ext.data.Store', {
						proxy: {
							type: 'ajax',
							method:'POST',
							timeout: 100000,
							extraParams: {
								"func"					: "kpodictionaries.getLiveSearchDataForAttribute",
								"currentDictionaryID"	: (that.dictId)?that.dictId:-1,
								"DictionaryTableName"	: that.DictionaryTableName,
								"CurrentPrimaryKey"		: that.CurrentPrimaryKey
							},
							url : urlPrefix,
							reader: {
								type: 'json',
								root: 'data'
							}
						},
						fields: ['id', 'name']
					});
					this.selectLiveSearch = Ext.create( 'Ext.form.ComboBox', {
						store:  that.ls_store,
						enableKeyEvents: true,
						id: that.fieldPrefix + '_serchField',
						width:330,
						minChars: 1,
						queryMode: 'remote',
						displayField: 'name',
						valueField: 'id',
						margin:0,
						renderTo: that.fieldPrefix + '_attrDisplayValueContainerSearch',
						style: {
							margin: '0px'
						},
						listeners: {
							select: function() {
								var params = {
									"func"					: "kpodictionaries.GetAttrDisplayValue",
									"currentDictionaryID"	: (that.dictId)?that.dictId:-1,
									"DictionaryTableName"	: that.DictionaryTableName,
									"CurrentPrimaryKey"		: that.CurrentPrimaryKey,
									"RecordID"				: this.value,
									"TableFieldName"		: that.TableFieldName
								};
								that.doRequest( params )
								.then( function( data ) {
									$('#' + that.fieldPrefix + '_attrDisplayValue' ).html( data.value.replace(/\\n/g,'</br>') );
									$('#' + that.fieldPrefix ).val( data.RecordID );
									that.displayValue = data.RecordID;
									$('#' + that.fieldPrefix ).trigger('change');
									$('#' + that.fieldPrefix + '_attrDisplayValue').show();
									$('#' + that.fieldPrefix + '_attrSearchBlock').hide();
								} )
								.caught( function( err ) {
									$( '#' + that.fieldPrefix + '_attrDisplayValue' ).html(' ');
									Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, err.message );
								} )
							},
							expand:function(field) {
								if( that.existsPrimaryDicts.length > 0 ) {
									
									var elPar, resPar=[], el,i = 0;
									for( i = 0; i<that.existsPrimaryDicts.length; i++ ){
										el = that.existsPrimaryDicts[i];
										var _v
										if( el.instance.type == 'mCascadeAttribute' ){
											_v = (typeof el.instance.value == 'string') ? parseInt( el.instance.value ) : el.instance.value;
										} else {
											_v = el.instance.displayValue;
										}
										elPar = {
											AndOr: el.AndOr,
											ID: el.ID,
											Order: el.Order,
											PrimaryDictID: el.PrimaryDictID,
											SecondaryDictID: el.SecondaryDictID,
											primaryValueData: {
												type:el.instance.type,
												value:_v
											}
										}
										resPar.push( elPar );
									}
									that.ls_store.getProxy().extraParams['cascadeAttrsParemeters'] = JSON.stringify( resPar );
								}
							},
							keyup: function( combo, event ) {
								if( that.existsPrimaryDicts.length > 0 ) {
									
									var elPar, resPar=[], el,i = 0;
									for( i = 0; i<that.existsPrimaryDicts.length; i++ ){
										el = that.existsPrimaryDicts[i];
										var _v
										if( el.instance.type == 'mCascadeAttribute' ){
											_v = (typeof el.instance.value == 'string') ? parseInt( el.instance.value ) : el.instance.value;
										} else {
											_v = el.instance.displayValue;
										}
										elPar = {
											AndOr: el.AndOr,
											ID: el.ID,
											Order: el.Order,
											PrimaryDictID: el.PrimaryDictID,
											SecondaryDictID: el.SecondaryDictID,
											primaryValueData: {
												type:el.instance.type,
												value:_v
											}
										}
										resPar.push( elPar );
									}
									that.ls_store.getProxy().extraParams['cascadeAttrsParemeters'] = JSON.stringify( resPar );
								}
							},
							blur: function() {
								$('#' + that.fieldPrefix + '_attrDisplayValue').show();
								$('#' + that.fieldPrefix + '_attrSearchBlock').hide();
							}
						}
					});
				};	
				
				this.showSelectValueWindow = function(){
					
					if( that.existsPrimaryDicts.length > 0 ) {
						
						var elPar, resPar=[], el,i = 0;
						for( i = 0; i<that.existsPrimaryDicts.length; i++ ){
							el = that.existsPrimaryDicts[i];
							var _v
							if( el.instance.type == 'mCascadeAttribute' ){
								_v = (typeof el.instance.value == 'string') ? parseInt( el.instance.value ) : el.instance.value;
							} else {
								_v = el.instance.displayValue;
							}
							elPar = {
								AndOr: el.AndOr,
								ID: el.ID,
								Order: el.Order,
								PrimaryDictID: el.PrimaryDictID,
								SecondaryDictID: el.SecondaryDictID,
								primaryValueData: {
									type:el.instance.type,
									value:_v
								}
							}
							resPar.push( elPar );
						}
						that.selectAttrDataStore.getProxy().extraParams['cascadeAttrsParemeters'] = JSON.stringify( resPar );
					}
					that.selectAttrDataStore.load();
					if( !that.selectValueDictionaryWindow.isVisible() ){
						that.selectValueDictionaryWindow.show();
					}
				};
				
				this.checkClearSecondaryValue = function( attrData ){
					var ins = attrData.instance;
					var params = {
						"func"					: "kpodictionaries.getLiveSearchDataForAttribute",
						"currentDictionaryID"	: (ins.dictId)?ins.dictId:-1,
						"DictionaryTableName"	: ( ins.type=='mCascadeAttribute' ) ? ins.tableName : ins.DictionaryTableName,
						"CurrentPrimaryKey"		: ins.CurrentPrimaryKey,
						"instanceType"			: ins.type,
						"currentValue"			: ( ins.type=='mCascadeAttribute' ) ? ins.value:ins.displayValue,
						"totalValuesCount"		: ( ins.type=='mCascadeAttribute' ) ? ins.totalCount : 0
					}
					if( ins.existsPrimaryDicts.length > 0 ) {
						self.__ins = ins;
						
						var elPar, resPar=[], el,i = 0;
						for( i = 0; i<ins.existsPrimaryDicts.length; i++ ){
							el = ins.existsPrimaryDicts[i];
							var _v
							if( el.instance.type == 'mCascadeAttribute' ){
								_v = ( typeof el.instance.value == 'string' ) ? parseInt( el.instance.value ) : el.instance.value;
							} else {
								_v = el.instance.displayValue;
							}
							elPar = {
								AndOr: el.AndOr,
								ID: el.ID,
								Order: el.Order,
								PrimaryDictID: el.PrimaryDictID,
								SecondaryDictID: el.SecondaryDictID,
								primaryValueData: {
									type:el.instance.type,
									value:_v
								}
							}
							resPar.push( elPar );
						}
						params['cascadeAttrsParemeters'] = JSON.stringify( resPar );
						self.__cascadeAttrsParemeters = JSON.stringify( resPar );
					};
					return that.doRequest( params )
					.then( function( data ) {
						//refresh secondary store
						
						self.__ins.ls_store.getProxy().extraParams['cascadeAttrsParemeters'] = self.__cascadeAttrsParemeters;
						self.__ins.ls_store.reload();
						
						if( data.ok && data.data.length > 0 ) {
							return false
						} else {
							if( data.ok && data.data.length == 0 ) {
								return true
							} else {
								return false
							}
						}
						return true
					} )
				};
				
				this.valueChanged = function(){
					
					if( that.existsSecondaryDicts.length > 0 ) {
						
						return Promise.map( that.existsSecondaryDicts, function( el ) {
							
							return that.checkClearSecondaryValue( el )
							.then( function( res ) {
								if( res ) {
									el.instance.clearValue();
								}
								return true
							} )
						} )
						
						.then( function( data ) {
							return true
						} )
					}
				};
				
				this.clearValue = function(){
					document.getElementById( that.fieldPrefix + '_attrDisplayValue' ).innerHTML = '';
					document.getElementById( that.fieldPrefix ).value = '';
					this.displayValue = null;
					$('#' + that.fieldPrefix ).trigger('change');
				};
				
				this.searchValue = function() {
					that.selectLiveSearch.setValue( null );
					$('#' + that.fieldPrefix + '_attrDisplayValue').css("display", "none");
					$('#' + that.fieldPrefix + '_attrSearchBlock').css("display", "block");
					that.selectLiveSearch.focus();
				};
				
				if( that.displayValue != undefined && that.displayValue != '' ){
					var params = {
						"func"		: "kpodictionaries.GetAttrDisplayValue",
						"currentDictionaryID"	: (that.dictId)?that.dictId:-1,
						"DictionaryTableName"	: that.DictionaryTableName,
						"CurrentPrimaryKey"		: that.CurrentPrimaryKey,
						"RecordID"				: that.displayValue
					};
					this.doRequest( params )
					.then( function( data ) {
						document.getElementById( that.fieldPrefix + '_attrDisplayValue' ).innerHTML = data.value.replace( /\\n/g, '</br>' );
						document.getElementById( that.fieldPrefix ).value = data.RecordID;
						$( that.fieldPrefix ).trigger( 'change' );	
					} )
					.caught( function( err ) {
						Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
					} )
				}
				Ext.apply( this, fieldPrefix, dictId, DictionaryTableName, CurrentPrimaryKey, readonly, displayValue, isEditMode, TableFieldName, img );
			} //constructor
		});
	}
});