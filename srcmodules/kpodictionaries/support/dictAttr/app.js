Ext.application({
	name: 'KPODictionariesAttr',
	appFolder: '../img/kpodictionaries/dictAttr',
	models:['selectAttrDataModel', 'editSysReferenceAttrDataModel'],
	stores:['selectAttrDataStore', 'editSysReferenceAttrDataStore'],
	controllers: ['main'],
	dictId:null,
	launch: function() {
		var	app = this;
		Ext.define('KPODictionariesAttr', {
			enableQuickTips: true,
			constructor: function( fieldPrefix, dictId, DictionaryTableName, CurrentPrimaryKey, readonly, displayValue, isEditMode, TableFieldName, attributeName, AnotherAttrFieldName, img ) {
				this.mainController = app.getController('main');
				var that					= this;
				this.fieldPrefix			= fieldPrefix;
				this.attributeName			= attributeName;
				this.dictId					= dictId;
				this.DictionaryTableName	= DictionaryTableName;
				this.CurrentPrimaryKey		= CurrentPrimaryKey;
				this.primaryKey				= null;
				this.displayValue			= displayValue;
				this.isEditMode				= isEditMode;  
				this.TableFieldName			= TableFieldName;
				this.AnotherAttrFieldName	= AnotherAttrFieldName;
				
				Ext.tip.QuickTipManager.init();
				
				this.selectAttrDataStore = Ext.create('KPODictionariesAttr.store.selectAttrDataStore', dictId, fieldPrefix );
				
				this.EditRecordToDictionary = function( DictID, DictTableName, actionType, pk, pkValue, selectRecord ){
					var that = this;
					var params = {
						"func"			: "kpodictionaries.GetDictionaryFields",
						"DictID"		: DictID,
						"DictTableName" : DictTableName,
						"pk"			: pk,
						"pkValue"		: pkValue
					};
					that.doRequest( params )
					.then( function( data ) {
						that.mainController.showDictAttrsForm( DictID, data, actionType, pk, pkValue, selectRecord, app, that );
					} )
					.caught( function( err ) {
						Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, err.message );
					} )
				};
				
				this.doEditRow = function( row ) {
					var that = this;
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
						var els = $( "[name='" + that.AnotherAttrFieldName + "']")
						if( data.AddTo.length > 0 ) {
							if( els.length > 0 ){
								// using getElementsByName instead of getElementById because INPUT Hidden does not contain ID attribute						
								els[0].value = data.AddTo[0][that.TableFieldName];
							} else{
								throw new Error(  'Could not find field <' + that.AnotherAttrFieldName + '>. Please contact with ECM administrators.');
							}
						}
						$('#' + that.fieldPrefix ).trigger('change');
						that.selectValueDictionaryWindow.close();
					} )
					.caught( function( err ) {
						Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, err.message );
					} )
				};
				
    			this.selectValueDictionaryWindow = Ext.create( 'widget.window',{
				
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
					items: [ {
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
					}, {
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
									var els = $( "[name='" + that.AnotherAttrFieldName + "']")
									if ( data.AddTo.length > 0 ) {
										if( els.length > 0 ){
											els[0].value = data.AddTo[0][that.TableFieldName];
										} else {
											throw new Error( 'Could not find field <' + that.AnotherAttrFieldName + '>. Please contact with ECM administrators.');
										}
									}
									$('#' + that.fieldPrefix ).trigger('change');
									$('#' + that.fieldPrefix + '_attrDisplayValue').show();
									$('#' + that.fieldPrefix + '_attrSearchBlock').hide();
								} )
								.caught( function( err ) {
									$( '#' + that.fieldPrefix + '_attrDisplayValue' ).html(' ');
									Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, err.message );
								} )
							},
							blur: function() {
								$('#' + that.fieldPrefix + '_attrDisplayValue').show();
								$('#' + that.fieldPrefix + '_attrSearchBlock').hide();
							}
						}
					});
				};	
				
    			this.showSelectValueWindow = function(){
					that.selectAttrDataStore.load();
					if( !that.selectValueDictionaryWindow.isVisible() ){
						that.selectValueDictionaryWindow.show();
					}
				};
				
				this.clearValue = function(){ 
					document.getElementById( that.fieldPrefix + '_attrDisplayValue' ).innerHTML = '';
					document.getElementById( that.fieldPrefix ).value = '';
					if (document.getElementById( that.AnotherAttrFieldName ) !== undefined && 
						document.getElementById( that.AnotherAttrFieldName ) !== null){
						document.getElementById( that.AnotherAttrFieldName ).value = '';
					}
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
				Ext.apply( this, fieldPrefix, dictId, DictionaryTableName, CurrentPrimaryKey, readonly, displayValue, isEditMode, TableFieldName, AnotherAttrFieldName, img );
			} //constructor
		});
	}
});