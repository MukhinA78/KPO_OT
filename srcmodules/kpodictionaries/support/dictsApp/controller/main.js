Ext.define('KPODictionaries.controller.main', {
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
	_init : function(){
		var this_app = KPODictionaries.app;
		this_app.headHeight = 250;
		this_app.getHeight = function(curHeight){
			var minHeight = 400;
			return (curHeight < minHeight)? minHeight: curHeight;
		};
		this_app.dic_viewport = Ext.create('Ext.panel.Panel', {
			renderTo: "dic_viewport-id",
			width: '100%',
			height: KPODictionaries.app.getHeight(Ext.getBody().getViewSize().height - KPODictionaries.app.headHeight),
			border: 0,
			align: 'stretch',
			layout: "border",
			items: [
				KPODictionaries.app.dictList,
				KPODictionaries.app.dictPanel
			]
		});
		// add filter by dictionary name
		this_app.dictList.addDocked([{ 	xtype:'panel',
			id			:	'filterbyDictnameID',
			border		:	1,
			bodyPadding	:	'3px',
			layout		:	'hbox',
			autoScroll	:	true,
			bodyStyle	:	'background:lightblue;min-height:50px;overflow-y: hidden;',
			items: [{
				xtype		: 'textfield',
				id			: 'DictionaryNameFilter___ID',
				hidden		: false,
				value		: '',
				emptyText	: 'dictionary name',
				labelStyle	: 'font-weight:bold',listeners: {
					el: {
						'keyup':function(e, dom, key){
							if( e.getKey( ) == Ext.EventObject.ENTER ){
								var vilterValue = Ext.getCmp( "DictionaryNameFilter___ID").value;
								KPODictionaries.app.dictsStore.getProxy().extraParams.nameFilterData = vilterValue;
								KPODictionaries.app.dictsStore.load();
							}
						}
					}
				}
			}, {
				xtype:'image', //Submit filters button
				border:0,
				id			:	'submitFilterbyDictnameID',
				src			: imgModPrefix +'/img/filter-icon.png',
				margin		: '5 0 0 5',
				height		: 15,
				width		: 15,
				listeners: {
					el: {
						click: function() {
							var vilterValue = Ext.getCmp( "DictionaryNameFilter___ID").value;
							KPODictionaries.app.dictsStore.getProxy().extraParams.nameFilterData = vilterValue;
							KPODictionaries.app.dictsStore.load();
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
							Ext.getCmp( "DictionaryNameFilter___ID").setValue('');
							KPODictionaries.app.dictsStore.getProxy().extraParams.nameFilterData = '';
							KPODictionaries.app.dictsStore.load();
						}
					}
				}
			}] 
		}]);
		this.w_height = Ext.getBody().getViewSize().height;
		this_app.dic_viewport.setHeight( KPODictionaries.app.getHeight(this.w_height - KPODictionaries.app.headHeight) );
			
		Ext.EventManager.onWindowResize(function () {
			//var width = Ext.getBody().getViewSize().width;
			//var height = Ext.getBody().getViewSize().height;
			
			this.w_height = Ext.getBody().getViewSize().height;
			this_app.dic_viewport.setHeight( KPODictionaries.app.getHeight(this.w_height - KPODictionaries.app.headHeight) );
		});
	},
	doRequest : function ( params, type ){
		return Promise.resolve( $.ajax({
			type: (type)?type:"POST",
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
	loadMaskShow : function( _target ){ 
		KPODictionaries.app.loadMask = new Ext.LoadMask({
			msg	: 'Please wait...',
			target	: _target
		});
		KPODictionaries.app.loadMask.show();
	},
	loadMaskClose : function() {
		if( KPODictionaries.app.loadMask ) {
			KPODictionaries.app.loadMask.hide();
			delete KPODictionaries.app.loadMask;
		}
	},
	selectRole: function( windowWidth, windowHeight ) {
		if( !KPODictionaries.app.selectRolePopUpWindow ) {
			var dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			var url = urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&" +
					 //"NoGroups=TRUE&NoUsers=TRUE" ) +
					"&title=Select role" + 
					"&formname=appForm" + 
					"&fieldprefix=SelectRoleInput";
			KPODictionaries.app.wPopUpWindowRole = window.open( url,
					'',
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			return new Promise( function( resolve, reject ) {
				if ( !KPODictionaries.app.eventRoleInterval ) {
					KPODictionaries.app.eventRoleInterval = window.setInterval( function() {
						
						if ( KPODictionaries.app.wPopUpWindowRole  == null || KPODictionaries.app.wPopUpWindowRole.closed ) {
							window.clearInterval( KPODictionaries.app.eventRoleInterval );
							var data= {
								'value':$('#SelectRoleInput_ID').val(),
								'name':$('#SelectRoleInput_Name').val(),
							}
							$('#SelectRoleInput_ID').val( null );
							$('#SelectRoleInput_Name').val( null );
							KPODictionaries.app.eventRoleInterval = null;
							KPODictionaries.app.wPopUpWindowRole = null;
							resolve( data );
						}
					}, 300 );
				} else {
					resolve( false );
				}
			});
		} else {
			throw new Error( "Window already open." );
		}
	},
	saveRole: function( dictID, recordID, roleID, roleName ) {
		var params = {
			func		: "kpodictionaries.addPermission",
			"DictID"	: dictID,
			"RecordID"	: recordID,
			"RoleID"	: roleID,
			"RoleName"	: roleName,
		};
		return KPODictionaries.app.mainController.doRequest( params )
		.then( function( data ) {
			return {
				"DictID"	: dictID,
				"RecordID"	: recordID,
				"RoleID"	: roleID,
				"RoleName"	: roleName
			}
		} )
	},
	addPermission : function( dictID, recordID ) {
		return this.selectRole( 700, 450 )
		.then( function( data ) {
			if( data ){
				var roleID = parseInt( data.value ),
					roleName = data.name;
				return KPODictionaries.app.mainController.saveRole( dictID, recordID, roleID, roleName )
				.then( function( data ) {
					return data
				} )
			} else {
				return false
			}
		} )
	},
	delPermission : function( dictID, recordID, roleID ) {
		var params = {
			func		: "kpodictionaries.delPermission",
			"DictID"	: dictID,
			"RecordID"	: recordID,
			"RoleID"	: roleID
		};
		return KPODictionaries.app.mainController.doRequest( params )
		.then( function( data ) {
			return true;
		} )
	},
	isAttrsValid : function() {
		var ret = true;
		if ( KPODictionaries.app.dictAttrStore.getCount() > 0 ) {
			return ret;
		}
		return false;
	},
	getLocationsFields : function(){
		var i = 0;
		var locationFieldsList  = new Array();
		for ( i = 0; i < LocalesList.length; i++ ){
			var field = Ext.create( 'Ext.form.TextField', {
				name: "LocationName_" + LocalesList[i],
				id: "LocationNameID_" + LocalesList[i],
				fieldLabel: dictsTr.Name_XLATEMsg + ' ( '+ LocalesList[i] + ' )',
				fieldLocation: LocalesList[i],
				allowBlank: false,
				width:'100%',
				labelWidth: 180,
				labelStyle: 'color: blue; font-weight: bold;',
				hasfocus:true,
				blankText: '',
				validator:function (value) {
					
					if ( value.length < 2 || value.length > 256 ){
						var str = dictsTr.RequireLengthStringXLATEMsg
						//'Длина строки должна быть не меньше 5 и не больше 256 символов';
						return  str.format( str, 2, 256 );
					}
					else return true;
				}
			});
			locationFieldsList.push( field );
		}
		return locationFieldsList;
	},
	deleteCurrentDictionary : function() {
		//Удалить текущий справочник?
		MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.DeleteCurrentDictionaryXLATEMsg, function(btn){
			if(btn === 'yes'){
				//some code
				var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
				if ( selectedRow.length > 0 ){
					var params = {
						func		: "kpodictionaries.DeleteDict",
						"DictID"	: selectedRow[0].data.ID,
						"DictTableName"	: selectedRow[0].data.TableName
					};
					return KPODictionaries.app.mainController.doRequest( params )
					.then( function( res ) {
						if( !res.ok ) {
							throw new Error( res.errMsg );
						}
						// Справочник успешно удалён.
						Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictionaryDeleteSuccessXLATEMsg );
						KPODictionaries.app.dictList.getStore().reload();
						KPODictionaries.app.dictList.getView().refresh();
						var dockedItems = KPODictionaries.app.dictPanel.getDockedItems();
						for ( ditem in dockedItems ){
						
							if( dockedItems[ditem].id == 'filtesPanelID') {
								KPODictionaries.app.dictPanel.removeDocked( dockedItems[ditem], true );
							}
						}
						KPODictionaries.app.dictPanel.getStore().removeAll();
						KPODictionaries.app.dictPanel.reconfigure( null, [] );
						KPODictionaries.app.dictPanel.getStore().sync();
					} )
					.caught( function( err ) {
						Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message );
					} );
				} else {
					Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictionaryIsNotSelectXLATEMsg );
				}
			}
		});
	},
	getLocationsNameItems:function( fieldprefix, imgid, labeltext, required, mode, editData, itIs ){
		
		var i = 0, _hidden = false;
		var locationFieldsList  = new Array();
		for ( i = 0; i < LocalesList.length; i++ ){
			var field;
			if( LocalesList[i] != CurrentLocale ){
				_hidden = true;
			}
			var __val = '';
			if( mode == 'Edit' && editData.OK && editData.value && editData.value.HeaderData && editData.value.HeaderData[ LocalesList[i] ] && itIs == 'DictName' ){
				__val = editData.value.HeaderData[ LocalesList[i] ].DictName;
			}
			if( mode == 'Edit' && editData.OK && editData.value && editData.value.HeaderData && editData.value.HeaderData[ LocalesList[i] ] && itIs == 'DictDescr' ){
				__val = editData.value.HeaderData[ LocalesList[i] ].DictDescr;
			}
			
			field = Ext.create( 'Ext.form.TextField', {
				name: fieldprefix + "Name_" + LocalesList[i],
				id: fieldprefix +"ID_" + LocalesList[i],
				fieldprefix: fieldprefix,
				fieldLocation: LocalesList[i],
				fieldLabel: labeltext,
				localesList: LocalesList,
				allowBlank: !required,
				labelAlign: 'top',
				readOnly: true,
				flex: 1,
				labelWidth: 180,
				labelStyle: 'color: blue; font-weight: bold;',
				hidden:_hidden,
				blankText: '',
				value: __val,
				validator:function (value) {
					if ( value.length < 2 || value.length > 256 ) {
						var str = dictsTr.RequireLengthStringXLATEMsg;
						return  str.format( str, 2, 256 );//'Длина строки должна быть не меньше 5 и не больше 256 символов';
					}/*
					else if ( this.fieldLocation == "_en_US" ){
					
						if ( !value.match(/^[A-Za-z0-9_]/i) ){
							
							return dictsTr.RequireSintaxLengthStringXLATEMsg;//'Строка должна содержать только латинские буквы, цифры, и символ подчеркивания';
						} else return true;
					}*/
					else return true;
				},
				listeners: {
					change: function(logEntry, newValue, oldValue, eOpts ) {
						KPODictionaries.app.DictChange = true;
						KPODictionaries.app.DictAttrChange = true;
					},
					el: {
						click: function() {
							var element = Ext.getCmp( this.id );
							if( element.localesList != undefined && element.localesList.length > 0 ){
								var localeValues = {};
								for ( i = 0; i < element.localesList.length; i++ ){
									localeValues[ element.localesList[i] ] =  Ext.getCmp( element.fieldprefix +"ID_" + element.localesList[i] ).value ;								
								}
							}
							KPODictionaries.app.mainController.showLocaleNameWindow( element.fieldprefix, localeValues );
						}
					} //DictName___ID'
				}
			});
			_hidden = false;
			locationFieldsList.push( field );
		}
		var image = Ext.create( 'Ext.Img', {
			id: imgid,
			style: 'background-color:white',
			src: imgModPrefix +'/img/multilingual18.gif',  // Use a URL in the icon config
			border:0,
			margin: '17 0 0 5',
			height:23,
			width:23,
			listeners: {
				el: {
					click: function() {
						var element = Ext.getCmp( fieldprefix +"ID_" + CurrentLocale );
						if( element.localesList != undefined && element.localesList.length > 0 ) {
							var localeValues = {};
							for ( i = 0; i < element.localesList.length; i++ ) {
								localeValues[ element.localesList[i] ] = Ext.getCmp( element.fieldprefix +"ID_" + element.localesList[i] ).value;
							}
						}
						KPODictionaries.app.mainController.showLocaleNameWindow( element.fieldprefix, localeValues );
					}
				}
			}
		});
		locationFieldsList.push( image );
		return locationFieldsList;
	},
	getJsonStrDictionatyStructure: function() {
		var obj = {};
		for( i = 0; i < LocalesList.length; i++ ) {
			obj["DictName"+ LocalesList[i]] = encodeURI( Ext.getCmp( 'DictionaryID_' + LocalesList[i] ).getValue() );
			obj["DictDescription"+ LocalesList[i]] = encodeURI( Ext.getCmp( 'DictionaryDescrID_' + LocalesList[i] ).getValue() );
		}
		obj["DictTableName"] = encodeURI( Ext.getCmp('DictTableName___ID').getValue() );
		obj["DictType"] = encodeURI( Ext.getCmp('DictType___ID').getValue() );
		obj["AttrsData"] = [];
		var i = 0;
		KPODictionaries.app.dictAttrStore.each( function( item ) {
			var subObj = {};
			for ( i = 0; i < LocalesList.length; i++ ) {
				subObj["AttrName" + LocalesList[i]] = encodeURI( item.data[ 'AttrName_' + LocalesList[i] ] );
			}
			subObj["InternalAttrName"] = encodeURI( item.data.InternalAttrName );
			subObj["AttrType"] = encodeURI( item.data.AttrType );
			
			if( item.data.AttributeID == '' || item.data.AttributeID == null ) {
				subObj["AttributeID"] = null;
			} else {
				subObj["AttributeID"] = item.data.AttributeID;
			}
			subObj["DisplayOrder"] = item.data.DisplayOrder;
			subObj["SortOrder"] = item.data.SortOrder;
			subObj["IsRequired"] = item.data.IsRequired;
			subObj["IsFiltering"] = item.data.IsFiltering;
			subObj["IsShowInTable"] = item.data.IsShowInTable;
			subObj["IsShowInChoice"] = item.data.IsShowInChoice;
			subObj["IsShowInAttribute"] = item.data.IsShowInAttribute;
			subObj["IsShowInFacet"] = item.data.IsShowInFacet;
			subObj["AttrDisplayType"] = item.data.AttrDisplayType;
			subObj["AttrValuesDivider"] = encodeURI( item.data.AttrValuesDivider );
			subObj["IsOrdering"] = item.data.IsOrdering;
			subObj["IsAPrimaryKey"] = item.data.IsAPrimaryKey;
			subObj["refDictId"] = item.data.refDictId;
			subObj["refSubtypeId"] = item.data.refSubtypeId;
			subObj["refRootObj"] = item.data.refRootObj;
			subObj["DateFormat"] = item.data.DateFormat;
			
			obj["AttrsData"].push( subObj );
		} );
		return JSON.stringify( obj );
	},
	
	CheckLostDataAfterUpdate: function( dictJsonData, oldDictJsonData ) {
		
		try{
			dictJsonData = decodeURIComponent( dictJsonData );
			oldDictJsonData = decodeURIComponent( oldDictJsonData );
			var oldData = JSON.parse( oldDictJsonData );
			var newData = JSON.parse( dictJsonData );
			//oldData = oldData[0];
			//newData = newData[0];
			
			var i = 0, j = 0;
			
			for ( i = 0; i < newData.AttrsData.length; i++ ) {
				for ( j = 0; j < oldData.AttrsData.length; j++ ) {
					// Проверка изменение типа
					if( oldData.AttrsData[j].AttributeID == newData.AttrsData[i].AttributeID && oldData.AttrsData[j].AttrType != newData.AttrsData[i].AttrType ){
						return Promise.resolve( { ok: true, data : true } );
					}
				}
			}
			
			for ( i = 0; i < oldData.AttrsData.length; i++ ){
				var find = false;
				for ( j = 0; j < newData.AttrsData.length; j++ ){
					// Проверка удаления атрибутов
					if( oldData.AttrsData[i].AttributeID == newData.AttrsData[j].AttributeID ){
						return Promise.resolve( { ok: true, data : true } )
					}
				}
			}
		} catch( e ){
			return Promise.resolve( { ok: false,errMsg : e.message } );
		}
		return Promise.resolve( { ok: true, data : false } );
	},
	
	saveCascadeFiltersData: function( data, secondaryDictID, primaryDictID ) {
		var i, conditionData, resConditions = [], requestData={};
		for( i=0; i<data.length; i++ ) {
			conditionData = data[ i ].data;
			conditionData['Order'] = i;
			resConditions.push( conditionData );
		}
		requestData.conditions = resConditions;
		requestData.secondaryDictID = secondaryDictID;
		requestData.primaryDictID = primaryDictID;
		var params = {
			"func"	: "kpodictionaries.SaveCascadeFilters",
			"requestData"	: JSON.stringify( requestData )
		};
		KPODictionaries.app.mainController.doRequest( params )
		.then( function( data ) {
			Ext.Msg.alert( dictsTr.WarninXLATEMsg,dictsTr.ValueSavedSuccessXLATEMsg );
		} )
		.caught( function( err ) {
			Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message );
		} );
	},
	
	saveDataToDictionary: function( DictID, currentDictionaryStructureData, showtype, pk, pkValue ){

		var noFillAttrsStr = ""
		var count = currentDictionaryStructureData.length, i = 0;
		var dataObject = [{
			"DictID":DictID.toString(),
			"AttrsData":[]
		}];
		var do_Save = false;
		var IsNotFillingRequired = false;
		var IsNotFillErrorStr = "";
		//var notFillAttr = "";
		
		KPODictionaries.app.AttrsChange = false;
		for (  i=0; i<count; i++ ) {
			
			var item = currentDictionaryStructureData[i];
			if( item.DisplayAttrName == '...' ){
				continue
			}
				
			var elID = 'FormAttrData' + item.InternalAttrName
			var elValue, elDisplayValue = "";
			// Если элемент не первичный ключ
			if( !item.IsAPrimaryKey ){
				if ( item.InternalDataType == 'UserAndGroups' ) {
					elValue = Ext.getCmp( elID + "_ID" ).getValue();
					elDisplayValue = Ext.getCmp( elID + "_Name" ).getValue();
				}else if ( item.InternalDataType == 'ObjectRef' ) {
					elValue = Ext.getCmp( elID + "_ID" ).getValue();
					elDisplayValue = Ext.getCmp( elID + "_Path" ).getValue();
				}else if ( item.InternalDataType == 'DictRef' ) {
					elValue = Ext.getCmp( elID + "_Dict" ).getValue();
				}else if ( item.InternalDataType == 'Date' ) {
					elValue = Ext.getCmp( elID ).getValue();
					if( elValue ) {
						elValue = Ext.Date.format( new Date( elValue ),'Y-m-d h:m:s' );
					}
				}else{
					elValue = Ext.getCmp( elID ).getValue();
				};
				
				if( elValue && typeof elValue == 'string' ) {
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
					"attrDisplayValue": (elDisplayValue)?encodeURI( elDisplayValue ).toString():"",
					"attrValue": elValue,
					"DateFormat": item.DateFormat,
				};
				dataObject[0].AttrsData.push( attrObj );
				
				if( item.IsRequired && ( elValue == null || elValue == undefined || elValue === '' || ( item.InternalDataType in [ 'String', 'LongString' ] && elValue.replace(/ /g,'') === '' ) ) ){
					
					IsNotFillingRequired = true;
					if( noFillAttrsStr != "" ) {
						noFillAttrsStr += ",";
					}
					noFillAttrsStr += "[" + item.DisplayAttrName + "]";
				}
				
				if( elValue != null && elValue != undefined && elValue !== '' ) {
					if ( typeof elValue == 'string' && elValue.replace( / /g, '' ) !== '' ) {
						do_Save = true;
					} else {
						if ( typeof elValue != 'string' ) {
							do_Save = true;
						}
					}
				}
			}
		}
		
		dataObject[0]["ShowRecordInSearch"] = ( ( Ext.getCmp( "show_Record_In_Search_ID" ).checked )?"1":"0" ).toString();
		dataObject[0]["ShowRecordInAttr"] = ( ( Ext.getCmp( "show_Record_In_Attr_ID" ).checked )?"1":"0" ).toString();
		
		if( !IsNotFillingRequired ){
			if ( do_Save ){
				var params = {
					func		: "kpodictionaries.SaveValueToDictionary",
					"Data"		: JSON.stringify( dataObject ),
					"UpdateType": showtype,
					"pk"		: pk,
					"pkValue"	: pkValue
				};
				KPODictionaries.app.mainController.doRequest( params )
				.then( function( data ) {
					Ext.Msg.alert( dictsTr.WarninXLATEMsg,dictsTr.ValueSavedSuccessXLATEMsg );
					KPODictionaries.app.currentDictionaryStore.load();
					AddDictionaryValueWin.close();
				} )
				.caught( function( err ) {
					Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message );
				} );
			} else {
				Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.AllFilesIsEmptyXLATEMsg );
			}
		}else{
			var err = dictsTr.RequiredFilesIsEmptyXLATEMsg;
			//IsNotFillErrorStr = err.format( err, "<span style='color:red'>"+noFillAttrsStr+"</span>"/*item.DisplayAttrName*/ );
			IsNotFillErrorStr = err.replace(/\{0\}/g, "<span style='color:red'>"+noFillAttrsStr+"</span>")
			Ext.Msg.alert( dictsTr.WarninXLATEMsg, IsNotFillErrorStr );
		}
	},
	MakeNewDictionary:function(){
		
		var	ok = false, i = 0, sumStrResult = '';
		var	requestCheckDictNamesParams = {
			"func": "kpodictionaries.CheckRepeatDictName",
			"DictionaryTableName": Ext.getCmp( 'DictTableName___ID' ).getValue()
		};
		for ( i = 0; i < LocalesList.length; i++ ) {
			requestCheckDictNamesParams[ "DictName_" + LocalesList[i] ] = decodeURIComponent( encodeURIComponent( Ext.getCmp('DictionaryID_'+LocalesList[i] ).getValue() ) );			
			if ( Ext.getCmp( 'DictionaryID_'+LocalesList[i] ).isValid() )
				ok = true;
			else {
				// Поле имя справочника должно быть заполнено.
				sumStrResult = ' ' + dictsTr.FieldDictionaryNameXLATEMsg;
			}
		}
		
		if( Ext.getCmp( 'DictTableName___ID' ).isValid() ) {
			ok = true;
		} else {	
			ok = true;
			if( sumStrResult != '' ) {
				sumStrResult += ', ' + dictsTr.TableDictionaryNameXLATEMsg;
			} else {
				sumStrResult += ' ' + dictsTr.TableDictionaryNameXLATEMsg;
			}
		};
		if ( ok ){
			// Проверяем корректность заполненности формы атрибутов
			if ( KPODictionaries.app.mainController.isAttrsValid() ) {
				ok = true;
			} else {
				// Атрибуты справочника заполнены не корректно.
				if( sumStrResult != '' ) {
					sumStrResult = dictsTr.CreateDictionaryNotFillinFormPrefixXLATEMsg + ' ' + sumStrResult + ' ' + dictsTr.CreateDictionaryNotFillinFormPostfixXLATEMsg ;
				} else {
					sumStrResult += dictsTr.CreateDictionaryNotAddedAttrsXLATEMsg ;
				}
			}
		}
		if( sumStrResult != '' ){
			ok = false;
			Ext.Msg.alert( dictsTr.WarninXLATEMsg, sumStrResult + '.' );
			return
		}
		if ( ok ){
			// Проверяем уникальность имён справочников
			KPODictionaries.app.mainController.doRequest( requestCheckDictNamesParams )
			.then( function( res ) {
				if( !res.ok ){
					throw new Error( res.errMsg );
				}
				if( !res.data ){
					// Справочник с таким именем уже существует
					throw new Error( res.errMsg );
				}
				// Продолжаем создавать справочник
				// Приступаем к сохранению структуры справочника.
				
				// [{ "DictName":"DictName", "DictInternalName":"DictInternalName", "AttrsData":[{ "DisplayOrder":0,"ValueIsRef":false,"IsFiltering":true, "IsOrdering":true}] }]
				var dictStructureData = {}
				for ( i = 0; i < LocalesList.length; i++ ){
					dictStructureData[ "DictName"+ LocalesList[i] ] = encodeURI( Ext.getCmp( 'DictionaryID_' + LocalesList[i] ).getValue() );
					dictStructureData[ "DictDescription"+ LocalesList[i] ] = encodeURI( Ext.getCmp( 'DictionaryDescrID_' + LocalesList[i] ).getValue() );
				}
				dictStructureData[ "DictTableName" ] = encodeURI( Ext.getCmp('DictTableName___ID').getValue() );
				dictStructureData[ "DictType" ] = encodeURI( Ext.getCmp('DictType___ID').getValue() );
				dictStructureData[ "AttrsData" ] = [];
				
				KPODictionaries.app.dictAttrStore.each(function( item ) {
					var attrObj = {};
					for ( i = 0; i < LocalesList.length; i++ ) {
						attrObj[ "AttrName" + LocalesList[i] ] = encodeURI( item.data[ 'AttrName_' + LocalesList[i] ] );
					}
					attrObj["InternalAttrName"] = encodeURI( item.data.InternalAttrName );
					attrObj["AttrType"] = encodeURI( item.data.AttrType );
					attrObj["DisplayOrder"] = item.data.DisplayOrder;
					attrObj["SortOrder"] = item.data.SortOrder;
					attrObj["IsRequired"] = item.data.IsRequired;
					attrObj["IsFiltering"] = item.data.IsFiltering;
					attrObj["IsShowInTable"] = item.data.IsShowInTable;
					attrObj["IsShowInChoice"] = item.data.IsShowInChoice;
					attrObj["IsShowInAttribute"] = item.data.IsShowInAttribute;
					attrObj["IsShowInFacet"] = item.data.IsShowInFacet;
					attrObj["AttrDisplayType"] = item.data.AttrDisplayType;
					attrObj["AttrValuesDivider"] = encodeURI( item.data.AttrValuesDivider );
					attrObj["IsOrdering"] = item.data.IsOrdering;
					attrObj["IsAPrimaryKey"] = item.data.IsAPrimaryKey;
					attrObj["refDictId"] = item.data.refDictId;
					attrObj["refSubtypeId"] = item.data.refSubtypeId;
					attrObj["refRootObj"] = item.data.refRootObj;
					attrObj["DateFormat"] = item.data.DateFormat;
					dictStructureData[ "AttrsData" ].push( attrObj );
				});
				
				var jsonStr = JSON.stringify( [ dictStructureData ] );
				KPODictionaries.app.DictChange = false;
				
				KPODictionaries.app.mainController.loadMaskShow( KPODictionaries.app.EditDictionaryStructureWindow );
				return KPODictionaries.app.mainController.doRequest( {
					"func"		: "kpodictionaries.SaveDictionaryStructure",
					"DictData"	: jsonStr
				} )
				.then( function( res ) {
					if( !res.ok ) {
						throw new Error( res.errMsg );
					}
					KPODictionaries.app.mainController.loadMaskClose();
					Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictionaryCreatedSuccessXLATEMsg );
					KPODictionaries.app.dictList.getStore().reload();
					KPODictionaries.app.dictList.getView().refresh();
					KPODictionaries.app.CreateWin.close();
				} )
			} )
			.caught( function( err ) {
				Ext.Msg.alert( dictsTr.WarninXLATEMsg, 'Error: ' + err.message );
			} );
		}
	},
	
	runUpdate : function( DictID, dictJsonData, oldDictJsonData ){
		return KPODictionaries.app.mainController.doRequest( {
			"func"			: "kpodictionaries.UpdateDictionaryStructure",
			"DictID"		: DictID,
			"DictData"		: dictJsonData,
			"OldDictData"	: ( oldDictJsonData == undefined ) ? '' : oldDictJsonData
		} )
		.then( function( res ) {
			return res;
		} )
		.caught( function( err ) {
			throw new Error( 'Error: ' + err.message );
		} );
	},
	
	ChangeMainDictionariesForFilters : function() {
		var i, requestData=[];
		var mainDictsData = KPODictionaries.app.mainDictsStore.data.items;
		for( i = 0; i<mainDictsData.length; i++ ) {
			var rec = {
				"PrimaryDictID":mainDictsData[ i ].data.ID,
				"SecondaryDictID":KPODictionaries.app.currentDictExtraParams.currentDictionaryID,
				"AndOr":mainDictsData[ i ].data.AndOr,
				"Order":i
			}
			requestData.push( rec );
		}
		requestData.secondaryDictID = KPODictionaries.app.currentDictExtraParams.currentDictionaryID;
		var DictID = -1, selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
		if ( selectedRow.length > 0 ){
			DictID = selectedRow[0].data.ID;
		}
		var params = {
			"func"	: "kpodictionaries.SaveMainDictionariesForFilters",
			"DictID"	: DictID,
			"requestData"	: JSON.stringify( requestData )
		};
		return KPODictionaries.app.mainController.doRequest( params )
		.then( function( res ) {
			if( !res.ok ) {
				throw new Error( res.errMsg );
			}
			return Promise.resolve( res );
		} )
	},
	
	ChangeSelectedDictionary : function() {
		var OldDictionaryDataStr = KPODictionaries.app.oldCurrentDictionaryStructure;
		var DictID, ok = false, i = 0;
		for ( i = 0; i < LocalesList.length; i++ ){
			if ( Ext.getCmp('DictionaryID_'+LocalesList[i]).isValid() ) {
				ok = true;
			} else {
				// Поле имя справочника должно быть заполнено.
				throw new Error(  dictsTr.RequiredDictionaryNameIsNotFillXLATEMsg );
			}
		}
		if( Ext.getCmp('DictTableName___ID').isValid() ) {
			ok = true;
		} else {
			ok = true;
			// Поле имя таблицы должно быть заполнено.
			throw new Error( dictsTr.RequiredDictionaryTableNameIsNotFillXLATEMsg );
		}
		
		if ( ok ){
			// Проверяем корректность заполненности формы атрибутов
			if ( KPODictionaries.app.mainController.isAttrsValid() ) {
				ok = true;
			} else {
				// Атрибуты справочника заполнены не корректно.
				throw new Error( dictsTr.RequiredDictionaryAttrsIsNotFillXLATEMsg );
			}
		}
		if ( ok ){
			// Продолжаем создавать справочник
			// Приступаем к сохранению структуры справочника.
			
			// [{ "DictName":"DictName", "DictInternalName":"DictInternalName", "AttrsData":[{ "DisplayOrder":0,"ValueIsRef":false,"IsFiltering":true, "IsOrdering":true}] }]
			var jsonStr = KPODictionaries.app.mainController.getJsonStrDictionatyStructure();
			KPODictionaries.app.DictChange = false;
			var selectedRow = KPODictionaries.app.dictList.getSelectionModel().getSelection();
			if ( selectedRow.length > 0 ){
				DictID = selectedRow[0].data.ID
				// Проверяем произойдёт ли потеря данных после обновления
				return KPODictionaries.app.mainController.CheckLostDataAfterUpdate( jsonStr, OldDictionaryDataStr )
				.then( function( result ) {
					if( !result.ok ) {
						throw new Error( result.errMsg );
					}
					if( result.ok && result.data ) {
						return new Promise( function( resolve_fnc, reject ) {
							MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.WarningLostDataXLATEMsg, function( btn ) {
								if('yes' === btn) {
									return resolve_fnc( KPODictionaries.app.mainController.runUpdate( DictID, jsonStr, OldDictionaryDataStr ) );
								} else {
									resolve_fnc( {"ok":false} );
								}
							} );
						} );
					}
					return KPODictionaries.app.mainController.runUpdate( DictID, jsonStr, OldDictionaryDataStr );
				} )
				.error( function( err ){
					throw new Error( err.message );
				} )
				.catch( function( err ){
					throw new Error( err.message );
				} )
				.caught( function( err ){
					throw new Error( err.message );
				} )
				/*
				if ( !KPODictionaries.app.mainController.CheckLostDataAfterUpdate( jsonStr, OldDictionaryDataStr ) ){
					return KPODictionaries.app.mainController.runUpdate( DictID, jsonStr, OldDictionaryDataStr );
				} else {
					return new Promise( function( resolve_fnc, reject ) {
						MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.WarningLostDataXLATEMsg, function( btn ) {
							if('yes' === btn) {
								return resolve_fnc( KPODictionaries.app.mainController.runUpdate( DictID, jsonStr, OldDictionaryDataStr ) );
							} else {
								resolve_fnc( {"ok":false} );
							}
						} );
					} );
				}*/
			} else{
				throw new Error( dictsTr.DictIsNotSelectXLATEMsg );
			}
		}
	},
	
	addNewAttrToAttrStore : function() {
		var storeData = {};
		for ( i = 0; i < LocalesList.length; i++ ) {
			//if ( !Ext.getCmp( "AttributeNameID_" + LocalesList[i] ).isValid() ) {
				//return false;
			//}
			storeData[ "AttrName_" + LocalesList[i] ] = decodeURIComponent(  encodeURIComponent( Ext.getCmp( "AttributeNameID_" + LocalesList[i]).getValue() ) );
		}
		storeData[ "InternalAttrName" ] = Ext.getCmp( "InternalAttrName___ID" ).getValue();
		storeData[ "AttrType" ] = Ext.getCmp( "AttrType___ID" ).getValue();		
		storeData[ "DateFormat" ] = Ext.getCmp( "DateFormat___ID" ).getValue();	
		// Если редактируем атрибут необходимо знать какой атрибут редактируем
		var _getValue = Ext.getCmp( "AttributeEdit___ID" ).getValue();
		if ( _getValue == '' || _getValue == null ) {
			storeData[ "AttributeID" ] = null;
		} else {
			storeData[ "AttributeID" ] = Ext.getCmp( "AttributeEdit___ID" ).getValue();
		}
		//
		storeData[ "DisplayOrder" ] = Ext.getCmp( "AttrDysplayOrder___ID" ).getValue();
		storeData[ "SortOrder" ] = Ext.getCmp( "AttrSortOrder___ID" ).getValue();
		storeData[ "IsRequired" ] = Ext.getCmp( "AttrIsRequired___ID" ).getValue();
		storeData[ "IsFiltering" ] = Ext.getCmp( "AttrIsFiltering___ID" ).getValue();
		storeData[ "IsShowInTable" ] = Ext.getCmp( "AttrIsShowInTable___ID" ).getValue();
		storeData[ "IsShowInChoice" ] = Ext.getCmp( "AttrIsShowInChoice___ID" ).getValue();
		storeData[ "IsShowInAttribute" ] = Ext.getCmp( "AttrIsShowInAttribute___ID" ).getValue();
		storeData[ "IsShowInFacet" ] = Ext.getCmp( "AttrIsShowInFacet___ID" ).getValue();
		storeData[ "AttrDisplayType" ] = Ext.getCmp( "AttrDisplayType___ID" ).getValue();
		storeData[ "AttrValuesDivider" ] = Ext.getCmp( "AttrValuesDivider___ID" ).getValue();
		storeData[ "IsOrdering" ] = Ext.getCmp( "AttrIsOrdering___ID" ).getValue();
		storeData[ "IsAPrimaryKey" ] = Ext.getCmp( "AttrIsAPrimaryKey___ID" ).getValue();
		
		var RefDictionaryVal = Ext.getCmp( "AttrRefDictionaryId___ID" ).getValue();
		
		if ( RefDictionaryVal > 0 ) {
			storeData[ "refDictId" ] = RefDictionaryVal;
		} else {
			storeData[ "refDictId" ] = null;
		}
		var RefSubtypeValue =  Ext.getCmp( "AttrRefSubtypeId___ID" ).getValue();
		if ( RefSubtypeValue > 0 ) {
			storeData[ "refSubtypeId" ] = RefSubtypeValue;
		} else {
			storeData[ "refSubtypeId" ] = null;
		}
		var ReferenceRootObjectValue =  Ext.getCmp( "ReferenceRootObject___ID" ).getValue();
		
		if ( ReferenceRootObjectValue > 0 ) {
			storeData[ "refRootObj" ] = ReferenceRootObjectValue;
		} else {
			storeData[ "refRootObj" ] = null;
		}
		try{
			KPODictionaries.app.dictAttrStore.add( storeData );
		} catch( e ){}
	},
	
	showLocaleNameWindow : function( fieldprefix, values ) {
		KPODictionaries.app.CurrentMultiLingualPrefix = fieldprefix
		if( !KPODictionaries.app.LocaleNameWindow.isVisible() ) {
			KPODictionaries.app.LocaleNameWindow.show();
			if ( KPODictionaries.app.LocaleNameWindow[ 'center' ] ) {
				KPODictionaries.app.LocaleNameWindow[ 'center' ]();
			}
			var i = 0;
			for ( i = 0; i < LocalesList.length; i++ ) {
				if( values ){
					Ext.getCmp( "LocationNameID_" + LocalesList[i] ).setValue( values[ LocalesList[ i ] ] );
				}
				Ext.getCmp( "LocationNameID_" + LocalesList[i] ).validate();
			}
		}
	},
	
	createNewDictionary: function( mode, editData ){
		var modObj;
		if ( !mode ) {
			modObj = KPODictionaries.app.CreateWin;
		} else if( mode == 'Edit' ) {
			modObj = KPODictionaries.app.EditDictionaryStructureWindow;
		}
		if ( mode == 'Edit' && editData ) {
			var k, attribute 
			for( k = 0; k< editData.value.CurrentDictionaryAttrs.length; k++ ){
				
				attribute = editData.value.CurrentDictionaryAttrs[k];
				var storeData = {};
				for ( i = 0; i < LocalesList.length; i++ ) {
					storeData[ "AttrName_" + LocalesList[i] ] = decodeURIComponent( encodeURIComponent( attribute['AttrName_' + LocalesList[i] ] ) );
				}
				storeData[ "InternalAttrName" ] = attribute.InternalAttrName;
				storeData[ "AttrType" ] = attribute.InternalDataType;
				
				// Если редактируем атрибут необходимо знать какой атрибут редактируем
				storeData[ "AttributeID" ] = attribute.ID;
				//
				storeData[ "DisplayOrder" ] = attribute.DisplayOrder;
				storeData[ "SortOrder" ] = attribute.SortOrder;
				storeData[ "IsRequired" ] = attribute.IsRequired;
				storeData[ "IsFiltering" ] = attribute.IsFiltering;
				storeData[ "IsShowInTable" ] = attribute.IsShowInTable;
				storeData[ "IsShowInChoice" ] = attribute.IsShowInChoice;
				storeData[ "IsShowInAttribute" ] = attribute.IsShowInAttribute;
				storeData[ "IsShowInFacet" ] = attribute.IsShowInFacet;
				storeData[ "AttrDisplayType" ] = attribute.AttrDisplayType;
				storeData[ "AttrValuesDivider" ] = attribute.AttrValuesDivider;
				storeData[ "IsOrdering" ] = attribute.IsOrdering;
				storeData[ "IsAPrimaryKey" ] = attribute.IsAPrimaryKey;
				
				var RefDictionaryVal = attribute.refDictId;
				
				if ( RefDictionaryVal > 0 ) {
					storeData[ "refDictId" ] = RefDictionaryVal;
				} else {
					storeData[ "refDictId" ] = null;
				}
				var RefSubtypeValue =  attribute.refSubtypeId;
				if ( RefSubtypeValue > 0 ) {
					storeData[ "refSubtypeId" ] = RefSubtypeValue;
				} else {
					storeData[ "refSubtypeId" ] = null;
				}
				var refRootObjValue =  attribute.refRootObj;
				if ( refRootObjValue > 0 ) {
					storeData[ "refRootObj" ] = refRootObjValue;
				} else {
					storeData[ "refRootObj" ] = null;
				}
				storeData[ "DateFormat" ] = attribute.DateFormat;
				try{
					KPODictionaries.app.dictAttrStore.add( storeData );
				} catch(e){ }
			}
		}
		
		var AddDictForm = Ext.widget('form', {
			
			width: Ext.getBody().getViewSize().width - 50,
			maxWidth: 1300,
			border: false,
			id:	"AddDictForm_ID",
			bodyPadding: 5,
			bodyStyle: 'background-color:white',
			layout: {
				type: 'vbox',
				align: 'stretch'
			},
			fieldDefaults: {
				labelAlign: 'top',
				labelWidth: 100,
				labelStyle: 'font-weight:bold'
			},
			items: [
			{
				xtype: 'panel',
				border:0,
				layout:'hbox',
				align: 'stretch',
				bodyStyle: 'background-color:white',
				items: KPODictionaries.app.mainController.getLocationsNameItems( 'Dictionary', 'FillDictName___ID', dictsTr.NameNewDictionaryXLATEMsg, true, mode, editData, 'DictName' ) // Наименование справочника
			}, {
				xtype: 'panel',
				border:0,
				layout:'hbox',
				align: 'stretch',
				bodyStyle: 'background-color:white',
				items: KPODictionaries.app.mainController.getLocationsNameItems( 'DictionaryDescr', 'FillDictDescrName___ID', dictsTr.DescrNewDictionaryXLATEMsg, false, mode, editData, 'DictDescr' ) // Описание справочника
			}, {
				xtype: 'combobox',
				id: 'DictType___ID',
				fieldLabel: dictsTr.TypeNewDictionaryXLATEMsg, // Тип справочника
				store: new Ext.data.SimpleStore({
					fields: [
						'Id', //числовое значение - номер элемента
						'Text' //текст
					],
					data:KPODictionaries.app.dictTypeData
				}),
				valueField:'Id',
				displayField:'Text',
				queryMode:'local',
				value: ( mode && mode == 'Edit' && editData && editData.value && editData.value.HeaderData )? editData.value.HeaderData[ CurrentLocale ][ 'DictType' ] : 0,
				allowBlank: false,
				listeners: {
					change: function(logEntry, newValue, oldValue, eOpts ){
						KPODictionaries.app.DictChange = true;
					}
				}
			}, {
				xtype: 'grid',
				id:'MainDictsGrid___ID',
				title: dictsTr.MainDictionariesForFiltersXLATEMsg, // Dictionary filters
				height: 200,
				bodyStyle: 'background-color:white',
				store: KPODictionaries.app.mainDictsStore,
				plugins: [Ext.create('Ext.grid.plugin.CellEditing', {
					clicksToEdit: 1
				})],
				tbar: [{
					text: dictsTr.AddNewDictXLATEMsg, // Add dict
					handler : function() {
						
						KPODictionaries.app.mainController.addNewMainDict();
					}
				} ],
				listeners:{
					select: function(record, value) {
						if( value && value.data && value.data.ID) {
							KPODictionaries.app.primaryDictExtraParams = {
								currentDictionaryID: value.data.ID
							};
						}
					}
				},
				multiSelect: false,
				singleSelect:true,
				selModel: Ext.create('Ext.selection.CheckboxModel', {
					injectCheckbox: 'last',
					mode: 'Single',
					checkOnly: true,
					showHeaderCheckbox: false } ),
				columns:[ {
					header: dictsTr.NameNewDictionaryXLATEMsg, //Secondary dictionary attribute ID
					dataIndex: 'ID',
					width: 160,
					flex: 1,
					renderer : function (value) {
						var record = KPODictionaries.app.dictsStore.findRecord("ID",value);
						if( record ){
							return record.data[ 'DisplayName_' + CurrentLocale ];
						}
						return null
					},
					editor: new Ext.form.field.ComboBox( {
						typeAhead: true,
						triggerAction: 'all',
						selectOnTab: true,
						store: KPODictionaries.app.dictsStoreForPrimarySelect,
						lazyRender: true,
						listClass: 'x-combo-list-small',
						valueField:'ID',
						displayField:'DisplayName_' + CurrentLocale,
						listeners:{
							change: function(logEntry, newValue, oldValue, eOpts ){
								KPODictionaries.app.primaryDictExtraParams = {
									currentDictionaryID: newValue
								};
							}
						}
					})
				}, {
					header: dictsTr.AndOrXLATEMsg, //And/Or
					dataIndex: 'AndOr',
					width: 160,
					flex: 1,
					renderer : function (value) {
						var record = KPODictionaries.app.andOrStore.findRecord("ID",value);
						if( record ){
							return record.data.Name
						}
						return null
					},
					editor: new Ext.form.field.ComboBox( {
						typeAhead: true,
						triggerAction: 'all',
						selectOnTab: true,
						store: KPODictionaries.app.andOrStore,
						lazyRender: true,
						listClass: 'x-combo-list-small',
						valueField:'ID',
						displayField:'Name'
					} )
				}, {
					xtype: 'actioncolumn',
					width:30,
					sortable: false,
					items: [{
						icon: imgModPrefix +'/img/delete.gif',
						tooltip: 'Delete',
						handler: function( grid, rowIndex, colIndex ) {
							KPODictionaries.app.mainDictsStore.removeAt(rowIndex);
						}
					} ]
				} ]
			},
			/* { // this code is left for example add (no selected) row in combobox
				xtype: 'combobox',
				id: 'MainDictForFilters___ID',
				flex:1,
				fieldLabel: dictsTr.MainDictionaryForFiltersXLATEMsg,
				store: KPODictionaries.app.dictsStore,
				valueField:'ID',
				displayField:'DisplayName_' + CurrentLocale,
				queryMode:'local',
				labelAlign: 'top',
				labelWidth: 100,
				disabled: false,
				forceSelection:false,
				labelStyle: 'font-weight:bold',
				value: ( mode && mode == 'Edit' && editData && editData.value && editData.value.HeaderData )? editData.value.HeaderData[ CurrentLocale ][ 'MainDictForFilters' ] : null,
				emptyText: 'No Selection',
				listConfig: {
					tpl: [	'<div class="my-boundlist-item-menu">No Selection</div>',
							'<tpl for=".">',
							'<div class="x-boundlist-item">{DisplayName_' + CurrentLocale + '}</div>',
							'</tpl>'],
					listeners: {
						el: {
							delegate: '.my-boundlist-item-menu',
							click: function() {
								Ext.getCmp( "MainDictForFilters___ID" ).clearValue();
							}
						}
					}
				},
				listeners:{
					change: function(logEntry, newValue, oldValue, eOpts ){
						KPODictionaries.app.DictAttrChange = true;
					}
				}
			}, */{
				xtype: 'textfield',
				id: 'DictTableName___ID',
				fieldLabel: dictsTr.NewDictionaryTableNameXLATEMsg, // Описание справочника
				//afterLabelTextTpl: required,
				value: ( mode && mode == 'Edit' && editData && editData.value && editData.value.HeaderData )? editData.value.HeaderData[ CurrentLocale ][ 'TableName' ] : "PMEDocsDictionary_",
				allowBlank: false,
				maskRe: /^[A-Za-z0-9_].*$/,
				validator:function (value) {
					if ( value.length<5 || value.length > 256 || value == "PMEDocsDictionary_" ){
						var str = dictsTr.RequireLengthStringXLATEMsg;
						return  str.format( str, 5, 256 )  + " " + dictsTr.ValueNotEqualDictionary_XLATEMsg;//'Длина строки должна быть не меньше 5 и не больше 256 символов';
					}
					else if (!value.match(/^[A-Za-z0-9_]+$/i))
						return dictsTr.RequireSintaxLengthStringXLATEMsg;//'Строка должна содержать только латинские буквы, цифры, и символ подчеркивания';
					else return true;
				},
				listeners: {
					change: function( logEntry, newValue, oldValue, eOpts ){
						KPODictionaries.app.DictChange = true;
					}
				}
			}, {xtype: 'grid',
				id:'AttrsGrid___ID',
				title: dictsTr.NewDictionaryAttrsXLATEMsg, // Атрибуты справочника
				height: 200,
				bodyStyle: 'background-color:white',
				store: KPODictionaries.app.dictAttrStore,
				//plugins: [KPODictionaries.app.rowEditing],
				tbar: [{
					text: dictsTr.CreateNewAttrDictionaryXLATEMsg, // Добавить атрибут
					handler : function() {
						
						KPODictionaries.app.mainController.addNewDictionaryAttr();
					}
				},{
					text: dictsTr.DeleteNewAttrDictionaryXLATEMsg, // Удалить атрибут
					handler : function() {
						
						var sm = Ext.getCmp('AttrsGrid___ID').getSelectionModel();
						
						// Нельзя удалять первичный ключ
						
						if( !sm.getSelection()[0].data.IsAPrimaryKey ){
						
							KPODictionaries.app.rowEditing.cancelEdit();
							KPODictionaries.app.dictAttrStore.remove(sm.getSelection());
							if (KPODictionaries.app.dictAttrStore.getCount() > 0) {
								sm.select(0);
							}
						} else {
							Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.WarningPKNotDelXLATEMsg );
						}
					}
				},{
					text: dictsTr.ChangeAttrDictionaryXLATEMsg, // Изменить атрибут
					//hidden: ( mode == 'Edit' && editData )?false:true,
					handler : function() {
						var selectedRow = Ext.getCmp( "AttrsGrid___ID").getSelectionModel().getSelection();
						if ( selectedRow.length > 0 ){
							if( selectedRow[0].data.IsAPrimaryKey != true ){
								if ( selectedRow.length > 0 ) {
									KPODictionaries.app.mainController.editCurrentDictionaryAttribute('Edit');
								} else {
									Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.AttrNotSelectXLATEMsg );
								}
							} else {
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.WarningPKIsNotEditXLATEMsg );
							}
						}else{
							Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.AttrNotSelectXLATEMsg );
						}
					}
				}],
				columns: [ {
					header: 'ID', //'Имя атрибута'
					dataIndex: 'AttributeID',
					maxWidth: 35
				}, {
					header: dictsTr.Name_XLATEMsg, //'Имя атрибута'
					dataIndex: 'AttrName_' + CurrentLocale,
					width: 160,
					flex: 1
				}, {
					header: dictsTr.InternalAttrNameXLATEMsg,  //'Внутренние имя атрибута'
					dataIndex: 'InternalAttrName',
					width: 160
				}, {
					header: dictsTr.TypeXLATEMsg,//'Тип атрибута'
					dataIndex: 'AttrType',
					width: 40
				}, {
					header: dictsTr.AttrDisplayOrderXLATEMsg,  //'Порядок отображения'
					dataIndex: 'DisplayOrder',
					width: 100
				}, {
					header: dictsTr.AttrIsRequiredXLATEMsg,  //'Обязательность'
					dataIndex: 'IsRequired',
					xtype: 'checkcolumn',
					width: 100,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.AttrIsFilteringXLATEMsg,  //'Фильтруемость'
					dataIndex: 'IsFiltering',
					xtype: 'checkcolumn',
					width: 100,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.IsShowInTableXLATEMsg,  //'Отображать в таблице'
					dataIndex: 'IsShowInTable',
					xtype: 'checkcolumn',
					width: 90,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.IsShowInChoiceXLATEMsg,  //'Отображать в выборе'
					dataIndex: 'IsShowInChoice',
					xtype: 'checkcolumn',
					width: 90,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.IsShowInAttributeXLATEMsg,  //'Отображать в выборе'
					dataIndex: 'IsShowInAttribute',
					xtype: 'checkcolumn',
					width: 90,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.DisplayTypeXLATEMsg, 
					dataIndex: 'AttrDisplayType',
					width: 80
				}, {
					header: dictsTr.ValuesDividerXLATEMsg,
					dataIndex: 'AttrValuesDivider',
					width: 50
				}, {
					header: dictsTr.IsOrderingXLATEMsg,//'Сортируемость'
					dataIndex: 'IsOrdering',
					xtype: 'checkcolumn',
					width: 70,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.IsAPrimaryKeyXLATEMsg,//'Первичный ключ'
					dataIndex: 'IsAPrimaryKey',
					xtype: 'checkcolumn',
					width: 100,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.refDictIdXLATEMsg,// Reference Dictionary ID
					dataIndex: 'refDictId',
					//xtype: 'textfield',
					width: 100
				}, {
					header: dictsTr.refSubtypeIdXLATEMsg,// Reference object subtype
					dataIndex: 'refSubtypeId',
					//xtype: 'textfield',
					width: 100
				}, {
					header: "Root Reference Object",// Root Reference Object
					dataIndex: 'refRootObj',
					//xtype: 'textfield',
					width: 150
				}, {
					header: dictsTr.AttrIsShowInFacetXLATEMsg,  //'Обязательность'
					dataIndex: 'IsShowInFacet',
					xtype: 'checkcolumn',
					width: 150,
					listeners: { beforecheckchange: function () { return false; } }
				}, {
					header: dictsTr.SortOrderXLATEMsg,  //'Порядок сортировки'
					dataIndex: 'SortOrder',
					width: 100
				}, {
					header: dictsTr.DateFormatXLATEMsg,  //'Date format'
					dataIndex: 'DateFormat',
					width: 100
				}]
			}]/*,
			buttons: [{
			//bbar: [{
				text: dictsTr.CreateXLATEMsg, //Create
				handler: function() {
					
					MakeNewDictionary();
				}
			}, {
				text: dictsTr.CancelXLATEMsg, //Cancel
				handler: function() {
				
					this.up('form').getForm().reset();
					this.up('window').hide();
				}
			}]*/
		});
		modObj.add( AddDictForm );
		modObj.show();
		var i = 0;
		for ( i = 0; i < LocalesList.length; i++ ) {
			Ext.getCmp("DictionaryID_" + LocalesList[i]).validate();
		}
		Ext.getCmp("DictTableName___ID").validate();
		if ( modObj['center'] ) {
			
			modObj['center']();
		}
	},
	
	showDictionaryDetails: function ( record ){
		
		KPODictionaries.app.currentDictExtraParams = {
			currentDictionaryID: record.get('ID'),
			limit:50
		}
		KPODictionaries.app.currentDictionaryStore.getProxy().extraParams = KPODictionaries.app.currentDictExtraParams;
		KPODictionaries.app.currentDictionaryStore.sorters.clear();
		KPODictionaries.app.currentDictionaryStore.load();
	},
	
	editCurrentDictionaryStructure: function( dictid ) {
		KPODictionaries.app.currentDictExtraParams = {
			currentDictionaryID: dictid,
			limit:50
		};
		KPODictionaries.app.mainController.doRequest( {
			"func"			: "kpodictionaries.GetCurrentDictionaryStructure",
			"DictID"		: dictid
		} )
		.then( function( res ) {
			KPODictionaries.app.mainController.createNewDictionary( 'Edit', res );
		} )
		.caught( function( err ) {
			Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorGetStructureDictionaryXLATEMsg + " " + err.message );
		} );
	},
	
	addAttributeToStorageDictd :function() {
		console.log( ">>>>" );
		// Проверяем заполненность атрибута ссылка на справочник
		//Ext.getCmp( 'AttrRefSubtypeId___ID').validator = undefined;
		//Ext.getCmp( 'AttrRefDictionaryId___ID').validator = function (value) {
		var sumErrorStr = '';
		if( !Ext.getCmp( 'AttrRefDictionaryId___ID' ).isValid() ) {
			if( sumErrorStr == '' ) {
				sumErrorStr += '[' + dictsTr.FieldDictReferenceXLATEMsg + ']';
			} else { 
				sumErrorStr += ', [' + dictsTr.FieldDictReferenceXLATEMsg + ']';
			}
		}
		
		if( !Ext.getCmp( 'AttrRefSubtypeId___ID' ).isValid() ){	
			if( sumErrorStr == '' ) {
				sumErrorStr += '[' + dictsTr.FieldSubTypeXLATEMsg + ']';
			} else { 
				sumErrorStr += ', [' + dictsTr.FieldSubTypeXLATEMsg + ']';
			}
		}
		KPODictionaries.app.DictAttrChange = false;
		var InternalNameOk = true;
		KPODictionaries.app.dictAttrStore.each( function( rec ) {
			if ( !rec.data.InternalAttrName || rec.data.InternalAttrName == Ext.getCmp( 'InternalAttrName___ID' ).getValue() ) {
				InternalNameOk = false;
			}
		} );
		if( InternalNameOk ){
			// Проверяем уникальность имён
			var NameOk = true;
			KPODictionaries.app.dictAttrStore.each(function(rec) {
				var i = 0;
				for ( i = 0; i < LocalesList.length; i++ ){
					if ( !Ext.getCmp( "AttributeNameID_" + LocalesList[i]).getValue() == rec.data[ 'AttrName_' + LocalesList[i] ] ) {
						console.log("!!!")
						NameOk = false;
					}
				}
			});
			
			if( NameOk ){
				if( !Ext.getCmp( 'AttributeNameID_' + CurrentLocale ).isValid() ){
					if( sumErrorStr == '' ){
						sumErrorStr += '[' + dictsTr.FieldAttributeNameXLATEMsg + ']';
					} else { 
						sumErrorStr += ', [' + dictsTr.FieldAttributeNameXLATEMsg + ']';
					}
				}
				if( !Ext.getCmp( 'InternalAttrName___ID' ).isValid() ){
					if( sumErrorStr == '' ) {
						sumErrorStr += '[' + dictsTr.FieldInternalAttributeNameXLATEMsg + ']';
					} else { 
						sumErrorStr += ', [' + dictsTr.FieldInternalAttributeNameXLATEMsg + ']';
					}
				}
				
				if( sumErrorStr == ''  ) {
					
					var PrimarykeyOk = true;
					if( ( Ext.getCmp( "AttrIsAPrimaryKey___ID" ).getValue() &&  Ext.getCmp( "AttrType___ID" ).getValue() == 'Integer' ) ||
						!Ext.getCmp( "AttrIsAPrimaryKey___ID" ).getValue() ){
						if ( PrimarykeyOk ){
							// Проверяем первичный ключ ( то что он один. )
							//....
							KPODictionaries.app.dictAttrStore.each(function(rec) { 
								if( rec.data.IsAPrimaryKey && Ext.getCmp( "AttrIsAPrimaryKey___ID" ).getValue() )
									PrimarykeyOk = false
							});
							if ( PrimarykeyOk ) {
								
								// Проверяем тот факт что атрибут сылка на справочник только один в списке.
								//var ReferenceDictOk = true;
								//KPODictionaries.app.dictAttrStore.each(function(rec) { 
								
								//	if( rec.data.AttrType ==  'DictRef' && Ext.getCmp( "AttrType___ID" ).getValue() == 'DictRef' )
								//		ReferenceDictOk = false
								//});
								
								//if ( ReferenceDictOk ){
								
								KPODictionaries.app.mainController.addNewAttrToAttrStore();
								KPODictionaries.app.CreateNewAttrWindow.close();
								//}else{
								
								//	Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorDictRefAlreadyExistXLATEMsg );
								//}
							} else {
								
								Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorPrimaryKeyAlreadyExist );
							}
						}
					} else {
						
						Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorPrimaryMustBeIntegerXLATEMsg );
					}
				} else {
					//Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorAttrNameNotFill );
					Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.CreateDictionaryNotFillinFormPrefixXLATEMsg + ' ' + '<span style=\'color:red;\'>' + sumErrorStr + '</span>');
				}
			} else {
				Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorCompareAttrName );
			}
		} else {
			Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.ErrorCompareInternalAttrName );
		}
	},
	
	newDictionaryAttrValidate : function() {
		
		var i = 0;
		for ( i = 0; i < LocalesList.length; i++ ) {
			if ( !Ext.getCmp( "AttributeNameID_" + LocalesList[i]).isValid() ) {
				return false;
			}
		}
		if ( !Ext.getCmp( "DictTableName___ID").isValid() ) {
			return false;
		}
		return true;
	},
	
	editCurrentDictionaryAttribute : function( mode ){
		
		KPODictionaries.app.mainController.addNewDictionaryAttr( mode );
	},
	
	addNewDictionaryAttr: function( mode ){
		
		var rowData;
		
		Ext.getCmp( 'AttributeEdit___ID' ).setValue( '' );
		if( mode == 'Edit' ){
		
			Ext.getCmp( "CreateSelectedAttribute_ID").hide();
			Ext.getCmp( "ChangeSelectedAttribute_ID").show();
			KPODictionaries.app.CreateNewAttrWindow.setTitle( dictsTr.WindowTitleAttrChangeXLATEMsg );
			try{
				var selectedRow = Ext.getCmp( "AttrsGrid___ID").getSelectionModel().getSelection();
				rowData = selectedRow[0].data;
				
				for( i = 0; i < LocalesList.length; i++ ) {
					Ext.getCmp( 'AttributeName' +'ID_' + LocalesList[i] ).setValue( rowData[ 'AttrName_' + LocalesList[i] ] );
				}
				
				Ext.getCmp( 'AttrType___ID' ).setValue( rowData.AttrType );
				Ext.getCmp( 'AttributeEdit___ID' ).setValue( rowData.AttributeID );
				Ext.getCmp( 'InternalAttrName___ID' ).setValue( rowData.InternalAttrName );
				Ext.getCmp( 'AttrDysplayOrder___ID' ).setValue( rowData.DisplayOrder );
				Ext.getCmp( 'AttrSortOrder___ID' ).setValue( rowData.SortOrder );
				Ext.getCmp( 'AttrIsRequired___ID' ).setValue( rowData.IsRequired );
				Ext.getCmp( 'AttrIsFiltering___ID' ).setValue( rowData.IsFiltering );
				Ext.getCmp( 'AttrIsShowInTable___ID' ).setValue( rowData.IsShowInTable );
				Ext.getCmp( 'AttrIsShowInChoice___ID' ).setValue( rowData.IsShowInChoice );
				Ext.getCmp( 'AttrIsShowInAttribute___ID' ).setValue( rowData.IsShowInAttribute );
				Ext.getCmp( "AttrIsShowInFacet___ID" ).setValue( rowData.IsShowInFacet );
				Ext.getCmp( 'AttrDisplayType___ID' ).setValue( rowData.AttrDisplayType );
				Ext.getCmp( 'AttrValuesDivider___ID' ).setValue( rowData.AttrValuesDivider );
				Ext.getCmp( 'AttrIsOrdering___ID' ).setValue( rowData.IsOrdering );
				Ext.getCmp( 'AttrIsAPrimaryKey___ID' ).setValue( rowData.IsAPrimaryKey );
				Ext.getCmp( 'AttrRefSubtypeId___ID' ).setValue( rowData.refSubtypeId );
				Ext.getCmp( 'ReferenceRootObject___ID' ).setValue( rowData.refRootObj );
				Ext.getCmp( 'AttrRefDictionaryId___ID' ).setValue( rowData.refDictId );
				Ext.getCmp( 'DateFormat___ID' ).setValue( rowData.DateFormat );
			} catch( e ) {
			}
		} else{
			
			Ext.getCmp( "CreateSelectedAttribute_ID").show();
			Ext.getCmp( "ChangeSelectedAttribute_ID").hide();
		}
		if( !KPODictionaries.app.CreateNewAttrWindow.isVisible() ){
			KPODictionaries.app.CreateNewAttrWindow.show();
			if (KPODictionaries.app.CreateNewAttrWindow['center']) {
				
				KPODictionaries.app.CreateNewAttrWindow['center']();
			}
			if ( rowData ) {
				KPODictionaries.app.mainController.checkAttrTypeValue( rowData.AttrType );
			}
			KPODictionaries.app.mainController.newDictionaryAttrValidate( );
		}
	},
	
	checkAttrTypeValue: function( val, mode ) {
		switch ( val ){
			case 'Date':
				Ext.getCmp( 'DateFormat___ID').setDisabled( false );
			break;
			case 'Integer':
				if( KPODictionaries.app.CreateNewAttrWindow.dictIsCreated == true ){
					Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( true );
				} else {
					Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( false );
				}	
				Ext.getCmp( 'AttrRefDictionaryId___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefSubtypeId___ID').setDisabled( true );
				Ext.getCmp( 'ReferenceRootObject___ID').setDisabled( true );
				Ext.getCmp( 'DateFormat___ID').setDisabled( true );
				//
				//Ext.getCmp( 'AttrIsFiltering___ID').setDisabled( false );
				//Ext.getCmp( 'AttrIsFiltering___ID').setValue( true );
				//
				Ext.getCmp( 'AttrIsOrdering___ID').setDisabled( false );
				Ext.getCmp( 'AttrIsOrdering___ID').setValue( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefSubtypeId___ID').setValue();
				Ext.getCmp( 'ReferenceRootObject___ID').setValue();
				Ext.getCmp( 'AttrRefDictionaryId___ID').setValue();
				Ext.getCmp( 'DateFormat___ID').setValue();
			break;
			case 'String':
				Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefSubtypeId___ID').setDisabled( true );
				Ext.getCmp( 'ReferenceRootObject___ID').setDisabled( true );
				Ext.getCmp( 'DateFormat___ID').setDisabled( true );
				//
				//Ext.getCmp( 'AttrIsFiltering___ID').setDisabled( false );
				//Ext.getCmp( 'AttrIsFiltering___ID').setValue( true );
				//
				Ext.getCmp( 'AttrIsOrdering___ID').setDisabled( false );
				Ext.getCmp( 'AttrIsOrdering___ID').setValue( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefSubtypeId___ID').setValue();
				Ext.getCmp( 'ReferenceRootObject___ID').setValue();
				Ext.getCmp( 'AttrRefDictionaryId___ID').setValue();
				Ext.getCmp( 'DateFormat___ID').setValue();
			break;
			case 'LongString':
				Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefSubtypeId___ID').setDisabled( true );
				Ext.getCmp( 'ReferenceRootObject___ID').setDisabled( true );
				Ext.getCmp( 'DateFormat___ID').setDisabled( true );
				//
				//Ext.getCmp( 'AttrIsFiltering___ID').setDisabled( false );
				//Ext.getCmp( 'AttrIsFiltering___ID').setValue( true );
				//
				Ext.getCmp( 'AttrIsOrdering___ID').setDisabled( false );
				Ext.getCmp( 'AttrIsOrdering___ID').setValue( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefSubtypeId___ID').setValue();
				Ext.getCmp( 'ReferenceRootObject___ID').setValue();
				Ext.getCmp( 'AttrRefDictionaryId___ID').setValue();
				Ext.getCmp( 'DateFormat___ID').setValue();
			break;
			case 'ObjectRef':
				Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefSubtypeId___ID').setDisabled( false );
				Ext.getCmp( 'ReferenceRootObject___ID').setDisabled( false );
				Ext.getCmp( 'DateFormat___ID').setDisabled( true );
				//
				//Ext.getCmp( 'AttrIsFiltering___ID').setDisabled( true );
				//Ext.getCmp( 'AttrIsFiltering___ID').setValue( false );
				//
				Ext.getCmp( 'AttrIsOrdering___ID').setDisabled( true ); 
				Ext.getCmp( 'AttrIsOrdering___ID').setValue( false );
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefSubtypeId___ID').validator = function (value) { 
					
					if ( value == '' || value == undefined || value == null ){
						return  'value is empty.'
					}
					else return true;
				}
				Ext.getCmp( 'AttrRefSubtypeId___ID').isValid();
				Ext.getCmp( 'AttrRefDictionaryId___ID').setValue();
				Ext.getCmp( 'DateFormat___ID').setValue();
			break;
			case 'UserAndGroups':
				
			break;
			case 'DictRef':
				Ext.getCmp( 'AttrIsAPrimaryKey___ID').setDisabled( true );
				Ext.getCmp( 'AttrRefDictionaryId___ID').setDisabled( false );
				Ext.getCmp( 'AttrRefSubtypeId___ID').setDisabled( true );
				Ext.getCmp( 'ReferenceRootObject___ID').setDisabled( true );
				Ext.getCmp( 'DateFormat___ID').setDisabled( true );
				//
				//Ext.getCmp( 'AttrIsFiltering___ID').setDisabled( true );
				//Ext.getCmp( 'AttrIsFiltering___ID').setValue( false );
				//
				Ext.getCmp( 'AttrIsOrdering___ID').setDisabled( true );
				Ext.getCmp( 'AttrIsOrdering___ID').setValue( false );
				Ext.getCmp( 'AttrRefSubtypeId___ID').validator = undefined;
				Ext.getCmp( 'AttrRefDictionaryId___ID').validator = function (value) { 
					
					if ( value == '' || value == undefined || value == null ){
						return  'value is empty.'
					}
					else return true;
				}
				Ext.getCmp( 'AttrRefDictionaryId___ID').isValid();
				Ext.getCmp( 'AttrRefSubtypeId___ID').setValue();
				Ext.getCmp( 'ReferenceRootObject___ID').setValue();
				Ext.getCmp( 'DateFormat___ID').setValue();
			break;
		}
	},
	
	editRecordLoading: false,
	
	editRecordToDictionary: function( DictID, DictTableName, actionType, pk, pkValue, selectRecord ){
		if( !KPODictionaries.app.mainController.editRecordLoading )	{ // Protection against double triggering
			KPODictionaries.app.mainController.editRecordLoading = true;
			KPODictionaries.app.mainController.doRequest( {
				func		: "kpodictionaries.GetDictionaryFields",
				"DictID"	: DictID,
				"DictTableName" : DictTableName,
				"pk":pk,
				"pkValue":pkValue
			} )
			.then( function( res ) {
				KPODictionaries.app.mainController.showDictAttrsForm( DictID, res, actionType, pk, pkValue, selectRecord );
			} )
			.finally( function(){
				KPODictionaries.app.mainController.editRecordLoading = false;
			})
			.caught( function( err ) {
				Ext.Msg.alert( dictsTr.WarninXLATEMsg, err.message );
				KPODictionaries.app.mainController.editRecordLoading = false;
			} );
		}
	},
	
	__doSelectUG : function( fieldPrefix ){
		//http://localhost/OTCS/llisapi.dll?func=user.SelectUserDlg&formname=PainterForm&fieldprefix=_1_1_4_1&title=%D0%92%D1%8B%D0%B1%D1%80%D0%B0%D1%82%D1%8C%20%D0%BF%D0%BE%D0%BB%D1%8C%D0%B7%D0%BE%D0%B2%D0%B0%D1%82%D0%B5%D0%BB%D1%8F&DisplayUserName&NoGroups=FALSE
		var w = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&NoGroups=FALSE&formname=Form_AddDictionaryValues&title=" + encodeURIComponent( dictsTr.SelectObjectXLATEMsg ) + "&fieldprefix=" + fieldPrefix, '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');			
	},
	
	__doSelectNode : function( fieldPrefix, subtype, rootRefObj ) {
		if( rootRefObj ) {
			window.open( urlPrefix + "?func=ll&objId=" + rootRefObj + "&objAction=targetBrowse&headerLabel=" + encodeURIComponent( dictsTr.SelectObjectXLATEMsg ) + "&selectScreen=%7B" + subtype + "%7D&formname=Form_AddDictionaryValues&fieldprefix=" + fieldPrefix, '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');
		} else {
			window.open( urlPrefix + "?func=ll&objAction=targetBrowse&headerLabel=" + encodeURIComponent( dictsTr.SelectObjectXLATEMsg ) + "&selectScreen=%7B" + subtype + "%7D&formname=Form_AddDictionaryValues&fieldprefix=" + fieldPrefix, '', 'height=440,width=600,resizable=yes,scrollbars=yes,menubar=no');
		}	
	},
	
	BrowseUG : function( fieldPrefix ) {
		KPODictionaries.app.mainController.__doSelectUG( fieldPrefix );
	},
	
	BrowseCS : function( fieldPrefix, subtype, rootRefObj ) {
		KPODictionaries.app.mainController.__doSelectNode( fieldPrefix, subtype, rootRefObj );
	},
	
	browseDict : function( fieldPrefix, dictid, NoShowInAttr ) {
		var SelectedDictStrureData = undefined;
		// Просмотр установленного справочника для выбора связанной записи
		
		var editSysReferenceAttrDataStore	= Ext.create('Ext.data.Store', {
			pageSize: 25,
			//autoLoad : true,
			remoteSort: true,
			model: 'KPODictionaries.model.editSysReferenceAttrDataModel',//'editSysReferenceAttrDataModel', //Reference to data model for grid
			proxy: {
				type: 'ajax', //Get data from server using Ajax
				extraParams: {
					currentDictionaryID: dictid,
					IsAttribute: ( NoShowInAttr )?1:0
				},
				url : urlPrefix + '?func=kpodictionaries.GetCurrentDictionaryData',
				reader: {
					type: 'json',
					totalProperty: 'totalCount',
					root: 'DicrionaryGridData' //Root struct in JSON responce
				}
			},
			listeners:{
				load: function(store){
					// Строим модель столбцы и хранилище для данных справочника
					// editSysReferenceAttrDataModel
					var EditDictSysRefAttrPanel =  Ext.getCmp("DictionaryDetailsGridID");
					var json = store.getProxy().getReader().jsonData;
					editSysReferenceAttrDataStore.model.prototype.fields.removeAll();
					SelectedDictStrureData = json;
					
					if( json != undefined && json.currentPrimaryKey != undefined ){
						KPODictionaries.app.currentSysAttrPrimaryKey = json.currentPrimaryKey;
					}
					if( json != undefined && json.columnData != undefined ){
						var ColumnsData = json.columnData;
						EditDictSysRefAttrPanel.reconfigure( null, ColumnsData );
					}
					
					if( json != undefined && json.DicrionaryGridData != undefined ){
						
						if( json.DicrionaryGridData.length > 0 ){
							
							// Получаем все ключи вместе с первичным ключём
							var k = 0;
							var keys = new Array();
							for( k = 0; k <  json.columnData.length; k++ ){
								keys.push( json.columnData[k].dataIndex );
							}
							for( k = 0; k <  keys.length; k++ ){
								editSysReferenceAttrDataStore.model.prototype.fields.add( new Ext.data.Field( keys[k] ) );
							}
						}
						EditDictSysRefAttrPanel.store.loadData( json.DicrionaryGridData );
					}
					EditDictSysRefAttrPanel.getView().refresh();
				}
			}
		});
		var CreateViewDictionaryWindow = Ext.create('widget.window',{
			title: dictsTr.DataOfDictionaryXLATEMsg,
			icon: imgModPrefix +'/img/dict.gif',  // Use a URL in the icon config
			tooltip: dictsTr.DataOfDictionaryXLATEMsg,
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
			closable:  true,
			modal: true,
			headerPosition: 'top',
			width: 700,
			layout: {
				type: 'vbox',
				align: 'stretch'
			},
			items: [{
				xtype: 'grid',
				margin:0,
				border:0,
				id:'DictionaryDetailsGridID',
				height: 400,
				bodyStyle: 'background-color:white',
				store: editSysReferenceAttrDataStore,
				columns: [],
				listeners: {
					itemdblclick: function( dv, record, item, index, e ) {
						
						var visDataStr = '', addToView = false;
						var AttrValuesDivider = "";
						for( i_rec in record.data ) {
							for( di = 0; di<SelectedDictStrureData.columnData.length; di++){
								var ch = SelectedDictStrureData.columnData[di];
								if( ch.IsShowInAttribute && ch.dataIndex == i_rec ) {
									addToView = true;
									AttrValuesDivider = ch.AttrValuesDivider
									if( AttrValuesDivider == undefined ) AttrValuesDivider = ''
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
							visDataStr = dictsTr.DataIsSelectedBotnotViewXLATEMsg;
						}
						var value = record.get( KPODictionaries.app.currentSysAttrPrimaryKey );
						Ext.getCmp( fieldPrefix + "_Dict" ).setValue( value );
						Ext.getCmp( fieldPrefix + "_DictViewData" ).setValue( visDataStr );
						CreateViewDictionaryWindow.close();
					}
				}
			}],
			bbar:[{
					xtype: 'button',
					icon: imgModPrefix +'/img/templsave.png',
					text: dictsTr.SelectXLATEMsg,// Заполнить
					tooltip: dictsTr.SelectXLATEMsg,
					handler: function() {
						var selectedRow = Ext.getCmp('DictionaryDetailsGridID').getSelectionModel().getSelection();
						if ( selectedRow.length > 0 ){
							var visDataStr = '', addToView = false;
							var AttrValuesDivider = "";
							record = selectedRow[0];
							for( i_rec in record.data ){
								
								for( di = 0; di<SelectedDictStrureData.columnData.length; di++){
									var ch = SelectedDictStrureData.columnData[di];
									
									if( ch.IsShowInAttribute && ch.dataIndex == i_rec ) {
										addToView = true;
										AttrValuesDivider = ch.AttrValuesDivider
										if( AttrValuesDivider == undefined ) AttrValuesDivider = ''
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
								visDataStr = dictsTr.DataIsSelectedBotnotViewXLATEMsg;
							}
							var value = selectedRow[0].data[ KPODictionaries.app.currentSysAttrPrimaryKey ];
							Ext.getCmp( fieldPrefix + "_Dict" ).setValue( value );
							Ext.getCmp( fieldPrefix + "_DictViewData" ).setValue( visDataStr );
							CreateViewDictionaryWindow.close();
						} else {
							Ext.Msg.alert( dictsTr.WarninXLATEMsg, dictsTr.DictRowIsNotSelectXLATEMsg );
						}
					}
				},{	
					text: dictsTr.CloseXLATEMsg, //Редактировать запись
					icon: imgModPrefix +'/img/iconcancel.png',
					tooltip: dictsTr.CloseXLATEMsg,
					handler : function() {
						CreateViewDictionaryWindow.close();
					}
				},"->",{
					xtype: 'pagingtoolbar',
					store: editSysReferenceAttrDataStore,
					displayMsg:  "<b style='color:blue;'>" + dictsTr.recordsFromToAllXLATEMsg +'</b>',
					beforePageText: dictsTr.pageXLATEMsg,
					afterPageText : dictsTr.ofXLATEMsg,
					emptyMsg: "<b style='color:#FF7755;'>" + dictsTr.notRecordsXLATEMsg +'</b>',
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
		
		if( !CreateViewDictionaryWindow.isVisible() ) {
			CreateViewDictionaryWindow.show();
			if (CreateViewDictionaryWindow['center']) {
				
				CreateViewDictionaryWindow['center']();
			}
		}
	},
	showDictAttrsForm: function( DictID, adata, showtype, pk, pkValue, selectRecord ){
		var	visibleAdd = false, visibleUpdate = false, datavalues;
		currentDictionaryStructureData = adata.attrsStructure;
		
		KPODictionaries.app.AttrsChange = false;
		//
		switch( showtype ){
			case	'add':
				visibleAdd = true;
				visibleUpdate = false;
				dataValues = undefined;
			break;
			case	'update':
				visibleAdd = false;
				visibleUpdate = true;
				dataValues = adata.attrsValue;
			break;
			case	'view':
				visibleAdd = false;
				visibleUpdate = false;
				dataValues = adata.attrsValue;
			break;
		}
		var count = currentDictionaryStructureData.length;
		var i = 0, item_el = undefined;
		var lWidth = 150, val, displayVal;
		var ItemsAttrList  = new Array();
		for ( i=0; i<count; i++ ) {
				
			var item = currentDictionaryStructureData[i];
			var requiredSign = ''
			if ( item.IsRequired ){
				
				requiredSign = '<b><span style=\'color:red;\'>*</span></b>'
			}
			if ( item.InternalDataType == 'String' ){
				var intName = item.InternalAttrName;
				if ( dataValues != undefined )  {
					val = dataValues[ intName ]; 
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
							
							var str = dictsTr.RequireLengthStringXLATEMsg
							return  str.format( str, 0, 256 );//'Длина строки должна быть не меньше 5 и не больше 256 символов';
						}
						else return true;
					},
					listeners: {
						change: function(logEntry, newValue, oldValue, eOpts ){
							KPODictionaries.app.AttrsChange = true;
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
							KPODictionaries.app.AttrsChange = true;
						}
					}
				});
			};
			if ( item.InternalDataType == 'Integer' && !item.IsAPrimaryKey ){
				var intName = item.InternalAttrName;
				if ( dataValues  != undefined ){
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
							KPODictionaries.app.AttrsChange = true;
						}
					}
				});
			}
			if ( item.InternalDataType == 'Date' && !item.IsAPrimaryKey ){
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
					name: item.InternalAttrName,
					readOnly: ( showtype == 'view' )?true:false,
					value: val,
					readOnly: ( showtype == 'view' )?true:false,
					id: 'FormAttrData' + item.InternalAttrName,
					listeners: {
						change: function(logEntry, newValue, oldValue, eOpts ){
							KPODictionaries.app.AttrsChange = true;
						}
					}
				});
			}
			if ( item.InternalDataType == 'DictRef' ){
				
				var refDictValue = item.refDictId;
				
				// Ссылка на справочник
				var internalNameSysRefAttrFrefix = item.InternalAttrName;
				if ( dataValues != undefined ) {
					val = dataValues[ internalNameSysRefAttrFrefix ]; 
				} else {
					val = '';
				}
				var visDataStr = '';
				if ( selectRecord != undefined && selectRecord != null && selectRecord.length > 0 ){
					for( i_rec in selectRecord[0].data ){
						var chName = ''
						try {
							var id = 0, includeToView = false, divider = " ";
							for ( id = 0; id < adata.refAttrsStructure.length; id++ ){
								var ch = adata.refAttrsStructure[id];
								chName = "ReferenceTableFieldPrefix_" + item.refDictId.toString() + "_"+ ch.InternalAttrName;
								if( chName == i_rec ){
									includeToView = true;
									divider = ch.AttrValuesDivider;
									break;
								}
							}
						} catch( e ) {
						}
						if( includeToView ) {
							valData = selectRecord[0].data[ chName ];
							if ( valData != undefined && valData != '' && i_rec != 'rownumber' ) {
								if( visDataStr != '' ) {
									visDataStr += ' ' + divider + ' ';
								}
								visDataStr += valData;
							}
							break;
						}
					}
				}
				item_el = Ext.create('Ext.panel.Panel', {
					border:0,
					bodyStyle: 'padding-bottom:5px;',
					InternalAttrName: item.InternalAttrName,
					layout: {
						type: 'hbox',
						align: 'center',
						pack: 'center'
					},
					items:[{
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
								KPODictionaries.app.AttrsChange = true;
							}
						}
					},{
						xtype:'panel',
						flex: 1,
						margin: "5 0 0 0",
						bodyStyle:{"background-color":"white"}, 
						readOnly: true,
						width: lWidth,
						//id: 'FormAttrDataText' + internalNameSysRefAttrFrefix + "_DictViewData",
						//forId: 'FormAttrData' + internalNameSysRefAttrFrefix + "_Dict",
						name: 'FormAttrDataText' + internalNameSysRefAttrFrefix + "_DictViewData",
						html: requiredSign + item.DisplayAttrName + ":",
						border:0//,
						//disabled:( showtype == 'view' )?true:false
						//,hidden:true
					},{
						xtype:'textfield',
						//flex: 1,
						readOnly: true,
						//disabled:( showtype == 'view' )?true:false,
						//fieldLabel: requiredSign + item.DisplayAttrName,
						id: 'FormAttrData' + internalNameSysRefAttrFrefix + "_DictViewData",
						name: 'FormAttrData' + internalNameSysRefAttrFrefix + "_DictViewData"
						,value: visDataStr
						,width: 203
						//,hidden:true
					},{	xtype:'button',
						width: 120,
						text: dictsTr.SelectRecordXLATEMsg,
						disabled:( showtype == 'view' )?true:false,
						refDictValue: refDictValue,
						internalNameSysRefAttrFrefix: internalNameSysRefAttrFrefix,
						handler:function(){
							KPODictionaries.app.AttrsChange = false;
							KPODictionaries.app.mainController.browseDict( 'FormAttrData' + this.internalNameSysRefAttrFrefix, this.refDictValue, true )
						}
					}]
				});
			}
			
			if ( item.InternalDataType == 'UserAndGroups' ){
				// Ссылка на системный документ
				var intName = item.InternalAttrName;
				if ( dataValues != undefined ) {
					val = dataValues[ intName ]; 
				} else {
					val = '';
				}
				if ( dataValues != undefined ) {
					displayVal = dataValues[ intName + "_DisplayAttrValue" ]; 
				} else {
					displayVal = '';
				}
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
							change: function(logEntry, newValue, oldValue, eOpts ) {
								KPODictionaries.app.AttrsChange = true;
							}
						}
					}, {
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel:  item.DisplayAttrName,
						id: 'FormAttrData' + intName + "_SavedName",
						name: 'FormAttrData' + intName + "_SavedNeme",
						value: displayVal
						,hidden:true
					}, {
						xtype:'textfield',
						flex: 1,
						readOnly: true,
						fieldLabel: requiredSign + item.DisplayAttrName,
						labelWidth: lWidth,
						id: 'FormAttrData' + intName + "_Name",
						name: 'FormAttrData' + intName + "_Name",
						value: displayVal
						//,hidden:true
					}, {
						xtype:'button',
						text: dictsTr.SelectObjectXLATEMsg,
						id: 'FormAttrData' + intName,
						disabled:( showtype == 'view' )?true:false,
						handler:function( ){
							KPODictionaries.app.mainController.BrowseUG( this.id );
						}
					}]
				});
			}
			
			if ( item.InternalDataType == 'ObjectRef' ){
				
				// Ссылка на системный документ
				var subType = item.refSubtypeId,
					intName = item.InternalAttrName,
					rootRefObj = item.RootRef;
				
				if ( dataValues != undefined ) {
					val = dataValues[ intName ];
				} else { 
					val = '';
				}
				if ( dataValues != undefined ) {
					displayVal = dataValues[ intName + "_DisplayAttrValue" ]; 
				} else {
					displayVal = '';
				}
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
								KPODictionaries.app.AttrsChange = true;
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
						text: dictsTr.SelectObjectXLATEMsg,
						id: 'FormAttrData' + intName,
						disabled:( showtype == 'view' )?true:false,
						handler:function(){
							KPODictionaries.app.mainController.BrowseCS( this.id, subType, rootRefObj )
						}
					}]
				});
			}
			if ( item_el != undefined ){
			
				ItemsAttrList.push( item_el );
			}
		};	
		
		ItemsAttrList.push({
			xtype: 'checkbox',
			id: 'show_Record_In_Attr_ID',
			fieldLabel: dictsTr.ShowRecordInAttrXLATEMsg,
			allowBlank: false,
			labelAlign: 'left',
			labelWidth: 150,
			fieldStyle : 'float:left;',
			checked : (adata.attrsValue.showInAttr)?true:false,
			labelStyle: 'font-weight:normal',
			//disabled:( showtype == 'view' )?true:false,
			readOnly: ( showtype == 'view' )?true:false,
			listeners:{
				change: function(logEntry, newValue, oldValue, eOpts ) {
					KPODictionaries.app.AttrsChange = true;
				}
			}
		});
		ItemsAttrList.push({
			xtype: 'checkbox',
			id: 'show_Record_In_Search_ID',
			fieldLabel: dictsTr.ShowRecordInSearchXLATEMsg,
			allowBlank: false,
			labelAlign: 'left',
			labelWidth: 150,
			fieldStyle : 'float:left;',
			checked : (adata.attrsValue.showInSearch)?true:false,
			labelStyle: 'font-weight:normal',
			//disabled:( showtype == 'view' )?true:false,
			readOnly: ( showtype == 'view' )?true:false,
			listeners:{
				change: function(logEntry, newValue, oldValue, eOpts ){
					KPODictionaries.app.AttrsChange = true;
				}
			}
		});
		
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
			bbar:[ {
				xtype:'button',
				icon: imgModPrefix +'/img/iconsave.png',
				text: dictsTr.SaveDataXLATEMsg,
				tooltip: dictsTr.SaveDataXLATEMsg,
				hidden: !visibleAdd,
				handler: function() {
					KPODictionaries.app.mainController.saveDataToDictionary( DictID, currentDictionaryStructureData, showtype, pk, pkValue );
				}
			}, {
				xtype:'button',
				icon: imgModPrefix +'/img/update.gif',
				tooltip: dictsTr.UpdateDataXLATEMsg,
				text: dictsTr.UpdateDataXLATEMsg,
				hidden: !visibleUpdate,
				handler: function() {
					KPODictionaries.app.mainController.saveDataToDictionary( DictID, currentDictionaryStructureData, showtype, pk, pkValue );
				}
			}, {
				text: dictsTr.CloseXLATEMsg, //Редактировать запись
				tooltip: dictsTr.CloseXLATEMsg,
				icon: imgModPrefix +'/img/iconcancel.png',
				handler : function() {
					AddDictionaryValueWin.close();
				}
			} ]
		} );
		
		AddDictionaryValueWin = Ext.create('widget.window', {
			title: dictsTr.AddDataToDictionaryXLATEMsg,
			icon: imgModPrefix +'/img/customview.gif',  // Use a URL in the icon config
			tooltip: dictsTr.AddDataToDictionaryXLATEMsg,
			width: 500,
			height:400,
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
			closable:  true,
			modal: true,
			headerPosition: 'top',
			layout:'border',
			//items: [ AttrsListPanel ],
			html:"<form id='Form_AddDictionaryValues' style='height:100%; margin:0;padding:0' name='Form_AddDictionaryValues'></form>",
			listeners: {
				show: function() {
					AttrsListPanel.render( 'Form_AddDictionaryValues' );
					var dockedItems = AttrsListPanel.items.items;
					
					if ( showtype == 'view' ){
						var form = Ext.get('Form_AddDictionaryValues').select(".x-form-text", true); //.x-form-field
						for ( t = 0; t<form.elements.length; t++ ){
							var el = form.elements[t];
							var elId = el.id;
							Ext.fly(elId).setStyle('color', 'gray');
						}
						
						for ( i = 0; i<dockedItems.length;i++ ){
							var xType = dockedItems[i].getXType();
							if (xType=='textareafield' || xType=='textfield'){
								
								dockedItems[i].setReadOnly(true);
							}
							if (xType=='panel'){
								var subItems = dockedItems[i].items.items;
								
								for ( n = 0; n<subItems.length;n++ ){
									xType = subItems[n].getXType();
									
									if (xType=='textfield'){
										
										subItems[n].setReadOnly(true);
									}else if(xType=='button'){
										subItems[n].setDisabled(true);
									}
								}
							}
						}
					} else{
						
						for ( i = 0; i<dockedItems.length;i++ ){
							
							try{
								dockedItems[i].setReadOnly( false );
							} catch(e){
								
							}
						}
					}
				},
				beforeclose: function(win) {
					
					if ( KPODictionaries.app.AttrsChange ){
						MyMessage.confirm( dictsTr.WarninXLATEMsg, dictsTr.CloseWindowXLATEMsg, function(btn){
							
							if(btn === 'yes'){
								AddDictionaryValueWin.destroy();
								win.close();
								AttrsListPanel.destroy();
								KPODictionaries.app.AttrsChange = false;
								return true;
							} else { return false; }
						});
					} else{
						AddDictionaryValueWin.destroy();
						win.close();
						AttrsListPanel.destroy();
						KPODictionaries.app.AttrsChange = false;
						return true;
					}
					
					return false;
				},
				close: function() {
				}
			}
		});
		
		if ( showtype == 'add' ) {
			AddDictionaryValueWin.setTitle( dictsTr.AddDataToDictionaryXLATEMsg );
		}
		if ( showtype == 'update' ) {
			AddDictionaryValueWin.setTitle( dictsTr.UpdateDataToDictionaryXLATEMsg );
		}
		if ( showtype == 'view' ) { 
			AddDictionaryValueWin.setTitle( dictsTr.ViewDataToDictionaryXLATEMsg );
		}
		AddDictionaryValueWin.show();
		if (AddDictionaryValueWin['center']) {
			AddDictionaryValueWin['center']();
		}
	},
	
	addNewMainDict: function() {
		var r = Ext.create('KPODictionaries.model.mainDictsModel', {
			'SecondaryDictID':null, 
			'PrimaryDictID':null
		});
		KPODictionaries.app.mainDictsStore.insert(0, r);
	},
	
	addNewFilter: function() {
		var r = Ext.create('KPODictionaries.model.dictFiltersModel', {
			'PrimaryAttributeID':null,
			'Condition':null,
			'SecondaryAttributeID':null,
			'AndOr':null
		});
		KPODictionaries.app.dictFiltersStore.insert(0, r);
		//cellEditing.startEditByPosition({row: 0, column: 0});
	},
	
	showSecondaryDataWindow: function( primaryDictionaryID, secondaryDictionaryID, primaryRecordID ){
		
		//to-do: rework store listener (load) for required data
		var seStore = Ext.create('KPODictionaries.store.secondaryDictionaryStore');
		seStore.getProxy().extraParams = {
			"currentDictionaryID": secondaryDictionaryID,
			"cascadeParemeters":JSON.stringify({
				"primaryDictionaryID":primaryDictionaryID,
				"secondaryDictionaryID":secondaryDictionaryID,
				"primaryRecordID":primaryRecordID
			} )
		};
		
		var seGrPanel = Ext.create('Ext.grid.Panel', {
			height: 200,
			bodyStyle: 'background-color:white',
			store: seStore,
			autoScroll: true,
			columns: [],
			bbar: {
				overflowX: 'auto',
				scrollable: {
					direction: 'horizontal'
					//,indicators: false
					, directionLock: true
				},
				items:["->",{
					xtype: 'pagingtoolbar',
					store: seStore,
					displayMsg:  "<b style='color:blue;'>" + dictsTr.recordsFromToAllXLATEMsg +'</b>',
					beforePageText: dictsTr.pageXLATEMsg,
					afterPageText : dictsTr.ofXLATEMsg,
					emptyMsg: "<b style='color:#FF7755;'>" + dictsTr.notRecordsXLATEMsg +'</b>',
					displayInfo: true
				}]
			}
		} );
		
		var seDataWin =  Ext.create('widget.window',{
			title: "Secondary grid data",
			icon: imgModPrefix +'/img/dict.gif', // Use a URL in the icon config
			tooltip: "Secondary grid data",
			autoHeight: true,
			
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
			width: 800,
			layout: {
				type: 'vbox',
				align: 'stretch'
			},
			items: [seGrPanel],
			listeners:{
				close:function( win ) {
					win.removeAll();
				}
			}
		} );
		seStore.seDataWin = seDataWin;
		seStore.seGrPanel = seGrPanel;
		seStore.load();
		seDataWin.show();
	}
});