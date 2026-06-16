angular.module( "Directives2", ["ng"] )
.directive( "conditionRow", [ "$compile", "$timeout", "$sce",  function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			imgPrefix:"=?",
			categories:'=?',
			templateAttrs:'=?',
			dialogScope:'=?',
			appScope: "=?"
		},
		require: 'ngModel',
		templateUrl: "../img/kpodocextension/DigitalCatalog/Settings/Templates/conditionRow.html",
		link: function ( scope, element, attrs, controller ) {
			scope.attrType = null;
			scope.attr = null;
			scope.appModel = scope.appScope.model;
			scope.prefix = scope.$id;
			
			scope.changeCategory = function() {
				scope.category = scope.ngModel.category;
				scope.attributes = $.extend( true, [], scope.templateAttrs[ scope.ngModel.category.toString() ].Children );
				scope.ngModel.data.category = scope.ngModel.category;
				$timeout( function(){
					scope.$apply();
				} );
			};
			
			scope.changeAttribute = function() {
				scope.ngModel.data.attribute = scope.ngModel.attribute;
				let attr;
				let a, b;
				
				for( a of scope.dialogScope.settings.rules ) {
					if( a.type == 0 && a.$$hashKey == scope.ngModel.$$hashKey ){
						
						for( attr of scope.attributes ) {
							if( attr.ID == scope.ngModel.attribute ) {
								scope.attrType = attr.Type;
								scope.attr = $.extend( false, {}, attr );
								break;
							}
						}
						break;
					}else if( a.type == 1 ) {
						for( b of a.data ) {
							if( b.type == 0 && b.$$hashKey == scope.ngModel.$$hashKey ){
								
								for( attr of scope.attributes ) {
									if( attr.ID == scope.ngModel.attribute ) {
										scope.attrType = attr.Type;
										scope.attr = $.extend( false, {}, attr );
										break;
									}
								}
								break;
							}
						}
					}
				}
				$timeout( function(){
					scope.$apply();
				} );
			};
			
			scope.changeAndOr = function() {
				scope.ngModel.data.andOr = scope.ngModel.andOr;
				$timeout( function(){
					scope.$apply();
				} );
			};
			
			scope.changeCondition = function() {
				scope.ngModel.data.condition =  scope.ngModel.condition;
				$timeout( function(){
					scope.$apply();
				} );
			};
			
			scope.changeValueCallBack = function( val ) {
				let a, b;
				for( a of scope.dialogScope.settings.rules ) {
					if( a.type == 0 && a.$$hashKey == scope.ngModel.$$hashKey ){
						a.data.value = val;
						break;
					}else if( a.type == 1 ) {
						for( b of a.data ) {
							if( b.type == 0 && b.$$hashKey == scope.ngModel.$$hashKey ){
								b.data.value = val;
								break;
							}
						}
					}
				}
				
				$timeout( function(){
					scope.$apply();
				} );
			}
			
			if( scope.ngModel && scope.ngModel.category ) {
				if( !scope.templateAttrs[ scope.ngModel.category.toString() ] ) {
					scope.dialogScope.appScope.modalScope.alert("", "Error. Waited category ID:" + scope.ngModel.category.toString() + " skipped in templates.", "error")
					return
				}
				
				scope.attributes = $.extend( true, [], scope.templateAttrs[ scope.ngModel.category.toString() ].Children );
				
				// activate attr by default
				scope.changeCategory();
				scope.changeAttribute();
				if( scope.attr ) {
					scope.attr.values = [ scope.ngModel.data.value ];
				}
			}
		}
	}
} ] )

.directive( "editRule", ["$compile", "$timeout", "$sce",  function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			messageScope:"=",
			directiveScope:"=",
			appScope: "=?"
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/Settings/Templates/editRule.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.gv = gv;
			scope.eHeight = 600;
			scope.eWidth = 1000;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.initHeaderText = scope.headerText;
			scope.closed = 0;
			scope.settings = {
				rules: []
			};
			
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function( eHeight, eWidth ) {
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			
			scope.addCorrespondence = function( obj ) {
				let currentObj = scope.settings.rules; 
				if( obj ) {
					currentObj = obj.data; 
				}
				currentObj.push( {
					type : 0,
					data : {
						category : null,
						attribute : null,
						condition : null,
						value : null,
						andOr: null
					}
				} );
				$timeout( function(){
					scope.$apply();
				} );
			};
			
			scope.addGroup = function(){
				scope.settings.rules.push( {
					type : 1,
					andOr: null,
					data : []
				} );
				$timeout( function(){
					scope.$apply();
				} );
			};
			
			scope.deleteCondition = function( keyX, keyY ) {
				
				let go = true, xRow = _.find( scope.settings.rules, { '$$hashKey' : keyX } );
				if( xRow && !keyY ) {
					_.remove(  scope.settings.rules, { '$$hashKey' : keyX } );
					go = false;
				} else if( !keyX ) {
					go = false;
				}
				if( go && keyY ) {
					let yRow = _.find( xRow.data, { '$$hashKey' : keyY } );
					if( yRow ) {
						_.remove(  xRow.data, { '$$hashKey' : keyY } );
					}
				}
				return true
			};
			
			scope.show = function( docID, data ) {
				scope.closed = 0;
				scope.ok = false;
				scope.docID = docID;
				scope.templateAttrs = data.templateAttrs;
				scope.documentName = data.documentName;
				scope.categories = [];
				scope.headerText = scope.initHeaderText + " for focument '" + scope.documentName + "'";
				// Preparation
				let key, keys = Object.keys( scope.templateAttrs );
				for( key of keys ){
					scope.categories.push( {
						id: parseInt( key ),
						name: scope.templateAttrs[ key ].DisplayName
					} );
				}
				scope.categories = _.sortByOrder(scope.categories, ['name'], ['asc'] );
				
				scope.messageScope.loading( "Please wait." );
				return scope.appScope.settingsModel.getDCSettings( scope.docID )
				.then( function( data ) {
					scope.messageScope.close();
					
					scope.settings = data;
					$timeout( function() { scope.$apply(); } );
					
					for( r of scope.settings.rules ) {
						if( r.type == 1 ) { //Group
							
							for( rg of r.data ) {
								rg.andOr = rg.data.andOr;
								rg.condition = rg.data.condition;
								rg.category = rg.data.category;
								rg.attribute = rg.data.attribute;
							}
						} else {
							r.andOr = r.data.andOr;
							r.condition = r.data.condition;
							r.category = r.data.category;
							r.attribute = r.data.attribute;
						}
					}
					
					angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
					return new Promise( function( resolve, reject ) {
						scope.eventInterval = window.setInterval( function() {
							if( scope.closed == 1 ) {
								window.clearInterval( scope.eventInterval );
								scope.eventInterval = null;
								return resolve ( scope.closeWindow() );
							}
						}, 300 );
					} );
				} )
				.caught( function( err ) {
					scope.messageScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( function() { scope.$apply(); } );
				} )
			};
			scope.closeWindow = function() {
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				scope.marginTop		=	scope.initMarginTop;
				scope.marginLeft	=	scope.initMarginLeft;
				return Promise.resolve( { "ok":scope.ok, "data": scope.data } );
			};
			scope.save = function() {
				let s, s1, newObj = $.extend( true, {}, scope.settings );
				for( s of newObj.rules ){
					delete s['$$hashKey' ];
					delete s['attribute' ];
					delete s['condition' ];
					delete s['category' ];
					if( s.type == 0 ) { delete s['andOr' ]; }
					if( Array.isArray( s.data ) ) {
						for( s1 of s.data ) {
							delete s1['$$hashKey' ];
							delete s1['attribute' ];
							delete s1['condition' ];
							delete s1['category' ];
							if( s1.type == 0 ) { delete s1['andOr' ]; }
						}
					}
				}
				scope.messageScope.loading( "Please wait." );
				//console.log(">>>>>",newObj );
				scope.appScope.settingsModel.dcSaveSettings( scope.docID, newObj )
				.then( function( res ){
					scope.closed = 1;
					scope.ok = true;
					scope.messageScope.alert( "", "Data successfully saved.", "message" );
					
				} )
				.caught( function( err ) {
					scope.messageScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( function(){
						scope.$apply();
					} );
				} )
				
			};
			angular.element( document ).ready( function() {
				$( '.windowTemplate_block_content' ).draggable( { handle:'.windowTemplate_block_header' } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.initMarginTop		=	scope.marginTop;
				scope.initMarginLeft	=	scope.marginLeft;
				scope.$apply();
			});
		}
	}
} ] )
.directive( "editExtDef", ["$compile", "$timeout", "$sce",  function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			imgPrefix:"@",
			headerText:"@",
			headerSrc:"@",
			messageScope:"=",
			directiveScope:"=",
			appScope: "=?"
		},
		templateUrl:	"../img/kpodocextension/DigitalCatalog/Settings/Templates/editExtDef.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.gv = gv;
			scope.eHeight = 600;
			scope.eWidth = 1000;
			scope.uploadDisabled = true;
			scope.directiveScope = scope;
			scope.initHeaderText = scope.headerText;
			scope.closed = 0;
			scope.existsDictionaries = gv.existsDictionaries;
			scope.itemTypes = [
				{ id : 1, name : "Select Text" },
				{ id : 2, name : "Text" },
				{ id : 3, name : "Number" },
				{ id : 4, name : "Dictionary" }
			]
			scope.def = { "items" : [] };
			scope.modalPageContent = function(eHeight, eWidth){
				return {
					'height':eHeight,
					'width': eWidth,
				};
			};
			
			scope.modalBlockContent = function( eHeight, eWidth ) {
				return {
					'height':eHeight-1,
					'width': eWidth,
					'margin-top' : scope.marginTop,
					'margin-left': scope.marginLeft
				};
			};
			scope.changeAfterAttribute = function() {
				console.log("*****************");
				if( scope.afterKey ) {
					let val = scope.afterKey;
					let pare = val.split( '_' );
					scope.def.AfterAttrID = pare[ 0 ];
					scope.def.AfterAttrIsExt = pare[ 1 ];
				} else {
					scope.def.AfterAttrID = null;
					scope.def.AfterAttrIsExt = null;
				}
			};
			scope.changeDictionary = function( key ) {
				let dictID, xRow = _.find( scope.def.items, { '$$hashKey' : key } );
				if( xRow ) {
					dictID = xRow.dictID;
					scope.messageScope.loading( "Please wait." );
					return scope.appScope.settingsModel.getDictionaryFields( dictID )
					.then( function( data ) {
						xRow.dictFields = data;
						scope.messageScope.close();
					} )
					.caught( function( err ) {
						scope.messageScope.alert( "Error", err.message, "error" );
					} )
					.finally( function() {
						$timeout( function() { scope.$apply(); } );
					} )
				}
			};
			
			scope.changeFilterType = function( key ) {
				let xRow = _.find( scope.def.items, { '$$hashKey' : key } );
				if( xRow && xRow.type == 4 ) {
					
					$timeout( function() { scope.$apply(); } );
				}
			};
			
			scope.addNewItem = function() {
				scope.def.items.push( {
					type: null,
					label: null,
					name: null,
					dictID: null,
					availableWords:null,
					dictFieldID: null
				} );
				$timeout( function() { scope.$apply(); } );
			};
			
			scope.delItem = function( key ) {
				let xRow = _.find( scope.def.items, { '$$hashKey' : key } );
				if( xRow  ) {
					_.remove( scope.def.items, { '$$hashKey' : key } );
					$timeout( function() { scope.$apply(); } );
				}
			};
			
			scope.show = function( CatID, AttrID, AttrType, Definition ) {
				if( Definition ) {
					if (typeof Definition === 'string' || Definition instanceof String) {
						scope.def = JSON.parse(Definition);
						if (typeof scope.def === 'string' || scope.def instanceof String) {
							scope.def = JSON.parse(scope.def);
						}
					} else {
						scope.def = Definition;
					}
				} else {
					scope.def = { items:[] };
				}
				
				scope.afterKey = ( ( scope.def.AfterAttrID ) ? scope.def.AfterAttrID : '' ) + '_' + ( ( scope.def.AfterAttrIsExt && scope.def.AfterAttrIsExt != '0' ) ? 1 : 0 );
				scope.closed = 0;
				scope.ok = false;
				scope.CatID = CatID;
				scope.AttrID = AttrID;
				scope.AttrType = AttrType;
				scope.headerText = scope.initHeaderText;
				scope.dataForSave = null;
				// Preparation
				scope.messageScope.loading( "Please wait." );
				return Promise.all( [
					scope.appScope.settingsModel.getExtDef( scope.CatID, scope.AttrID ),
					scope.appScope.getCategoryAttr( scope.CatID ),
					scope.appScope.getExtCategoryAttr( scope.CatID, scope.AttrID ) ] )
				.spread( function( data, catAttributes, catExtAttributes ) {
					
					scope.messageScope.close();
					scope.catAttributes = _.union( catAttributes, catExtAttributes );
					
					if( !scope.def.AfterAttrID ) {
						if( catAttributes.length > 0 ) {
							scope.def.AfterAttrID = catAttributes[ catAttributes.length - 1 ].ID;
						} else {
							scope.def.AfterAttrID = -1;
						}
					}
					scope.defRows = data;
					angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeIn( 1 );
					$timeout( function() { scope.$apply(); } );
					return new Promise( function( resolve, reject ) {
						scope.eventInterval = window.setInterval( function() {
							if( scope.closed == 1 ) {
								window.clearInterval( scope.eventInterval );
								scope.eventInterval = null;
								return resolve ( scope.closeWindow() );
							}
						}, 300 );
					} );
				} )
				.caught( function( err ) {
					scope.messageScope.alert( "Error", err.message, "error" );
				} )
				.finally( function() {
					$timeout( function() { scope.$apply(); } );
				} )
			};
			
			scope.save = function() {
				
				var newObj = $.extend( true, {}, scope.def );
				if( !newObj.AttributeName ){
					scope.messageScope.alert( "", "Attribute name is required field.", "warning" );
					return;
				}
				if( scope.AttrType == 1 && !newObj.valueTemplate ) {
					scope.messageScope.alert( "", "Value template is required field.", "warning" );
					return;
				}
				if( scope.AttrType == 1 && newObj.items.length > 0 ) {
					_.forEach( newObj.items, function( item ) {
						
						if( !item.label ) {
							scope.messageScope.alert( "", "Item Label is required field.", "warning" );
							return;
						}
						if( !item.name ) {
							scope.messageScope.alert( "", "Item Name is required field.", "warning" );
							return;
						}
						if( !item.type ) {
							scope.messageScope.alert( "", "Item type is required field.", "warning" );
							return;
						}
						if( item.type == 4 && !item.dictID ) {
							scope.messageScope.alert( "", "Item Dictionary is required field.", "warning" );
							return
						}
						if( item.type == 4 && !item.dictFieldID ) {
							scope.messageScope.alert( "", "Item Dictionary Field is required field.", "warning" );
							return
						}
						delete item['$$hashKey' ];
						if( item.dictFields ) {
							delete item.dictFields;
						}
					} )
				}
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				scope.marginTop		=	scope.initMarginTop;
				scope.marginLeft	=	scope.initMarginLeft;
				scope.ok = true;
				scope.dataForSave = newObj;
			};
			
			scope.closeWindow = function() {
				scope.closed = 1;
				angular.element( '#' + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
				
				scope.marginTop		=	scope.initMarginTop;
				scope.marginLeft	=	scope.initMarginLeft;
				return Promise.resolve( { "ok" : scope.ok, "data":scope.dataForSave } );
			};
			
			angular.element( document ).ready( function() {
				$( '.windowTemplate_block_content' ).draggable( { handle:'.windowTemplate_block_header' } );
				scope.marginTop			=	-1 * scope.eHeight/2;
				scope.marginLeft		=	-1 * scope.eWidth/2;
				scope.initMarginTop		=	scope.marginTop;
				scope.initMarginLeft	=	scope.marginLeft;
				scope.$apply();
			});
		}
		
	}
} ] );