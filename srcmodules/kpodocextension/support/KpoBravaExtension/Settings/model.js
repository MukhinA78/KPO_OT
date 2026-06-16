app.factory('SettingsModel', ['$http', function() {
	function Model(data) {
		if (data) {
			this.setData(data);
		}
	};
	Model.prototype = {
		setData: function(data) {
			angular.extend(this, data);
		},
		
		dcSaveSettings : function( nodeID, obj ) {
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.dcSaveSettings",
					"dataObj": JSON.stringify( obj ),
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return true
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		checkPermissions : function() {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func"	:	"ddcatalog.checkPermissions"
				}
			} ) )
			.then( function( res ){
				return Promise.resolve( res );
			} )
		},
		getCategoryAttr : function( catID ){
			if( catID ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"sscommon.GetAttrsOfCategory",
						"CatID"	:	catID
					}
				} ) )
				.then( function( res ){
					if( res.OK ) {
						return res.value;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					throw new Error( err.message );
				} )
			} else {
				return Promise.resolve({"value":[]});
			}
		},
		getExtCategoryAttr : function( catID, attrID ){
			if( catID ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"ddcatalog.getAttrsOfExtCategory",
						"CatID"	:	catID,
						"attrID"	:	attrID
					}
				} ) )
				.then( function( res ){
					
					if( res.ok ) {
						return res.data;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					throw new Error( err.message );
				} )
			} else {
				return Promise.resolve({"value":[]});
			}
		},
		getExtDef : function( catID, attrID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getExtDef",
					"catID": catID,
					"attrID": attrID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					return res.data[0].Def;
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		getAttrDef : function( catID, attrID ){
			if( catID ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"ddcatalog.getAttrDefByID",
						"CatID"	:	catID,
						"AttrID"	:	attrID
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						return res.data;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					throw new Error( err.message );
				} )
			} else {
				return Promise.resolve( { "value":[] } );
			}
		},
		getExtAttrDef : function( catID, attrID ){
			if( catID ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: gv.urlPrefix,
					data: {
						"func"	:	"ddcatalog.getExtAttrDefByID",
						"CatID"	:	catID,
						"AttrID"	:	attrID
					}
				} ) )
				.then( function( res ){
					if( res.ok ) {
						return res.data;
					} else {
						throw new Error( res.errMsg );
					}
				} )
				.caught( function( err ) {
					throw new Error( err.message );
				} )
			} else {
				return Promise.resolve({"value":[]});
			}
		},
		getDictionaryFields : function( dictID ) {
			if( dictID ) {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url	: gv.urlPrefix,
					data:{
						"func":"kpodictionaries.GetDictionaryFields",
						"DictID":dictID
					}
				}) )
				.then( function( res ){
					if( res.OK ) {
						return res.attrsStructure;
					} else {
						throw new Error( res.errMsg );
					}
				} )
			} else {
				return Promise.resolve( {"value" : []} );
			}
		},
		getDCSettings : function( nodeID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.urlPrefix,
				data: {
					"func": "ddcatalog.getDCSettingsByNode",
					"nodeID": nodeID
				}
			} ) )
			.then( function( res ) {
				if( res.ok ) {
					if (typeof res.data.Settings === 'string' || res.data.Settings instanceof String ) {
						res.data.Settings = JSON.parse( res.data.Settings );
						if (typeof res.data.Settings === 'string' || res.data.Settings instanceof String ) {
							res.data.Settings = JSON.parse( res.data.Settings );
						}
					}
					return res.data.Settings
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		getDictionaryFields : function( dictID ) {
			if( dictID ) {
				return Promise.resolve( $.ajax( {
					type	: "POST",
					url		: gv.urlPrefix,
					data	: {
						"func" : "kpodictionaries.GetDictionaryFields",
						"DictID" : dictID
					}
				} ) )
				.then( function( res ){
					if( res.OK ) {
						return res.attrsStructure;
					} else {
						throw new Error( res.errMsg );
					}
				} )
			} else {
				return Promise.resolve( {"value" : []} );
			}
		}
	};
	return Model;
}]);