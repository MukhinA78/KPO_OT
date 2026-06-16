Ext.define('KPODictionariesMCascadeAttr.controller.main', {
	extend: 'Ext.app.Controller',
	constructor: function( app ) {
		this.app = app;
	},
	
	doRequest : function ( params, dataType, headers, url, type ){
		if( !headers ) {
			return Promise.resolve( $.ajax({
				type: ( type ) ? type : "POST",
				url: (url) ? url: urlPrefix,
				dataType:( dataType )?dataType:'json',
				data: params
			} ) )
			.then( function( res ){
				if ( typeof res !== 'object' ){
					var bufStr = res.replace(/\r\n/g," ");
					res = eval( '(' + bufStr + ')' );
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
				dataType:( dataType )?dataType:'json',
				headers: headers,
				data: params
			} ) )
			.then( function( res ){
				return res
			} )
		}
	},
	
	addValue : function( value ) {
		
		if( !value ){
			return;
		};
		var that = this;
		this.app.EditAttrValueWindow.setLoading( true );
		var savedIds = "{" + value.toString() + "}";
		var params = {
			"func"		: "kpodictionaries.SaveAttrMultiValue",
			"isOldSchema"			: (this.app.isOldSchema)?1:0,
			"currentDictionaryID"	: this.app.dictId,
			"currentAttrID"			: this.app.attrId,
			"currentCatID"			: this.app.attrCatId,
			"currentVersion"		: this.app.currentVersion,
			"currentDocID"			: this.app.value,
			"RecordIDS"	: savedIds,
			"objID": ( this.app.requestObjId ) ? this.app.requestObjId : 0
		};
		
		this.doRequest( params )
		.then( function( data ) {
			return that.valuesChanged()
			.then( function( ) {
				return that.reShowInitAttrValue()
				.then( function( ) {
					that.addedValues = true;
					return Promise.resolve( true );
				} )
			} )
		} )
		.caught( function( err ) {
			Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, "2: " + err.message );
		} )
		.finally( function(){
			that.app.EditAttrValueWindow.setLoading( false );
			that.app.ValuesAttrDataStore.load();
		} )
	},
	
	addValues : function() {
		var selectedRows = Ext.getCmp(this.app.fieldPrefix + '_DictionaryDetailsGridID').getSelectionModel().getSelection();
		if( selectedRows.length == 0 ){
			Ext.Msg.alert( attrXLATEMsg.WarninXLATEMsg, attrXLATEMsg.DictRowIsNotSelectXLATEMsg );
		} else {
			this.app.EditAttrValueWindow.setLoading( true );
			this.addedValues = [];
			var that = this;
			Ext.each(selectedRows, function(rec, index) {
				that.addedValues.push( rec.data[ that.app.CurrentPrimaryKey ] );
			});
			var savedIds = "{" + this.addedValues.toString() + "}";
			var params = {
				"func"		: "kpodictionaries.SaveAttrMultiValue",
				"isOldSchema"			: (this.app.isOldSchema)?1:0,
				"currentDictionaryID"	: this.app.dictId,
				"currentAttrID"			: this.app.attrId,
				"currentCatID"			: this.app.attrCatId,
				"currentVersion"		: this.app.currentVersion,
				"currentDocID"			: this.app.value,
				"RecordIDS"	: savedIds,
				"objID": ( this.app.requestObjId ) ? this.app.requestObjId : 0
			};
			
			this.doRequest( params )
			.then( function( data ) {
				return that.valuesChanged()
				.then( function( ) {
					return that.reShowInitAttrValue()
					.then( function( ) {
						that.addedValues = true;
						return Promise.resolve( true );
					} )
				} )
			} )
			.caught( function( err ) {
				Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, "2: " + err.message );
			} )
			.finally( function(){
				that.app.EditAttrValueWindow.setLoading( false );
				that.app.ValuesAttrDataStore.load();
			} )
		}
	},
	
	reShowInitAttrValue : function() {
		var that = this;
		var params = {
			"func"		: "kpodictionaries.GetMultiAttrData",
			"isOldSchema": (this.app.isOldSchema)?1:0,
			"currentDictionaryID"	: this.app.dictId,
			"currentAttrID"			: this.app.attrId,
			"currentCatID"			: this.app.attrCatId,
			"currentVersion"		: this.app.currentVersion,
			"currentDocID"			: this.app.value,
			"page":1,
			"limit":10
		};
		return this.doRequest( params, 'text' )
		.then( function( data ) {
			if( data.totalCount ){
				that.app.totalCount = data.totalCount
			} else {
				that.app.totalCount = 0;
			}
			if( data.totalCount ) {
				return that.getDisplayAttrValue()
				.then( function( dValue ) {
					document.getElementById( that.app.fieldPrefix + '_attrCountRecords' ).innerHTML = data.totalCount.toString();
					var resData = dValue.results.data;
					var dV = resData[0] + "<br/>" + resData[1] + "<br/>...";
					document.getElementById( that.app.fieldPrefix + '_DictDisplayValue' ).innerHTML = dV;
				} )
				
			} else{
				document.getElementById( that.app.fieldPrefix + '_attrCountRecords' ).innerHTML = '0';
				document.getElementById( that.app.fieldPrefix + '_DictDisplayValue' ).innerHTML = '';
			}
			return Promise.resolve( true )
		} )
		.caught( function( err ) {
			throw new Error( attrXLATEMsg.ErrorXLATEMsg, "1: " + err.message );
		} )
	},
	
	getDisplayAttrValue : function( ) {
		var headers = {
			OTCSticket: decodeURIComponent( $.cookie('LLCookie'))
		};
		var url = urlPrefix + "/api/v2/kpodictionaries/getMDictDisplayValue";
		var data = {
				'dict_id': this.app.dictId,
				'dict_table': this.app.tableName, //required
				'pk': this.app.CurrentPrimaryKey, //required
				'attr_id': this.app.attrId,
				'cat_id': this.app.attrCatId,
				'page': 1,
				'limit': 2,
				'attribute_value': this.app.value,
				'node_ver': this.app.currentVersion
		};
		return this.doRequest( data, null, headers, url, 'GET' )
		.then( function( data ) {
			return data;
		} )
	},
	
	editValueWindow : function(){
		
		this.app.EditAttrValueWindow.setTitle( attrXLATEMsg.EditValuesTitleXLATEMsg + " ( " + this.app.attributeName + " )" );
		this.app.ValuesDataPanel.setTitle( attrXLATEMsg.ValuesDataXLATEMsg+ " ( " + this.app.attributeName + " )" );
		
		if( this.app.existsPrimaryDicts.length > 0 ) {
			
			var elPar, resPar=[], el,i = 0;
			for( i = 0; i<this.app.existsPrimaryDicts.length; i++ ){
				el = this.app.existsPrimaryDicts[i];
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
		}
		this.app.SelectAttrDataStore.getProxy().extraParams['cascadeAttrsParemeters'] = JSON.stringify( resPar );
		this.app.DictionaryDataPanel.show();
		Ext.getCmp( this.app.fieldPrefix + '_buttonBar' ).show();
		this.app.SelectAttrDataStore.load();
		this.app.ValuesAttrDataStore.load();
		if( !this.app.EditAttrValueWindow.isVisible() ){
			this.app.EditAttrValueWindow.show();
		}
	},
	
	showValueWindow : function(){
		this.app.EditAttrValueWindow.setTitle( attrXLATEMsg.ValuesDataXLATEMsg + " (" + this.app.attributeName + " )" );
		Ext.getCmp( this.app.fieldPrefix + '_buttonBar' ).hide();
		this.app.ValuesDataPanel.setTitle( null );
		if( this.app.ValuesDataPanel.getHeader() ) {
			this.app.ValuesDataPanel.getHeader().hide();
		}
		this.app.DictionaryDataPanel.hide();
		this.app.SelectAttrDataStore.load();
		this.app.ValuesAttrDataStore.load();
		if( !this.app.EditAttrValueWindow.isVisible() ){
			this.app.EditAttrValueWindow.show();
		}
	},
	
	clearValue : function(){
		var that = this;
		if( this.app.existsPrimaryDicts.length > 0 ) {
			
			var elPar, resPar=[], el,i = 0;
			for( i = 0; i<this.app.existsPrimaryDicts.length; i++ ){
				el = this.app.existsPrimaryDicts[i];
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
		} else {
			return
		}
		var params = {
			"func"				: "kpodictionaries.clearCascadeAttrvalue",
			"cascadeAttrsParemeters"	: JSON.stringify( resPar ),
			"pk":	this.app.CurrentPrimaryKey,
			"value":	this.app.value
		};
			
		return this.doRequest( params )
		.then( function( res ) {
			if( res.ok ) {
				return that.reShowInitAttrValue()
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			Ext.Msg.alert( attrXLATEMsg.ErrorXLATEMsg, "3: " + err.message );
		} )
	},
	
	checkClearSecondaryValue : function( attrData ){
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
		};
		return this.doRequest( params )
		.then( function( data ) {
			if( data.ok && data.data.length > 0 ) {
				return false
			} else {
				if( data.ok && data.data.length == 0 ) {
					return true
				} else {
					return false
				}
			}
		} )
	},
	
	valuesChanged : function(){
		var that = this;
		if( this.app.existsSecondaryDicts.length > 0 ) {
			
			return Promise.map( this.app.existsSecondaryDicts, function( el ) {
				return that.checkClearSecondaryValue( el )
				.then( function( res ) {
					if( res ) {
						el.instance.clearValue();
					}
					return Promise.resolve( true )
				} )
			} )
			
			.then( function( data ) {
				return Promise.resolve( true )
			} )
		} else {
			return Promise.resolve( true )
		}
	}
} );