angular.module( "DirectivesAttributesExt", ["ng"] )
.directive( "attributeExtField", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			changeValueCallBack:'&',
			appScope:'=?',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/attributeExtField.html",
		link: function ( scope, element, attrs, controller ) {
			scope.$watch('ngModel', function(newValue, oldValue) {
				$timeout( function() { scope.$apply(); } );
			} );
		}
	}
} ] )
.directive( "compaundText", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			imgPrefix:'=?',
			modalScope:'=?',
			appScope:'=?',
			changeValueCallBack:'&',
			appModel:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/compaundTextFieldAttr.html",
		link: function ( scope, element, attrs, controller ) {
			
			scope.$watch('ngModel', function(newValue, oldValue) {
				if ( ( typeof scope.ngModel.Definition === 'string' || scope.ngModel.Definition instanceof String ) && scope.ngModel.Definition != '' ) {
					scope.ngModel.Definition = ( scope.ngModel.Definition ) ? JSON.parse( scope.ngModel.Definition ) : null;
					if (typeof scope.ngModel.Definition === 'string' || scope.ngModel.Definition instanceof String) {
						scope.ngModel.Definition = JSON.parse( scope.ngModel.Definition );
					}
				} else {
					scope.definition = scope.ngModel.Definition;
				}
				scope.definition = scope.ngModel.Definition;
				scope.itemsData = {};
				scope.prefix = ( scope.prefix ) ? scope.prefix : '';
				scope.id = scope.prefix + "_Attr_Ext_" + ( ( scope.ngModel.CategoryID ) ? scope.ngModel.CategoryID : "" ) + 
					"_" + ( ( scope.ngModel.AttributeID ) ? scope.ngModel.AttributeID : "" );
				
				if( !scope.ngModel.values ){
					scope.ngModel.values = [];
				}
				if( scope.definition &&  scope.definition.items &&  scope.definition.items.length > 0 ) {
					
					return Promise.map( scope.definition.items, function( item ) {
						scope.itemsData[ item.name ] = { availableValues:[] };
						scope.itemsData[ item.name ]["value"] = null;
						switch( item.type ) {
							case 1:  //Select Text
								scope.itemsData[ item.name ]["availableValues"] = item.availableWords.split(',');
								for( i = 0; i < scope.itemsData[ item.name ]["availableValues"].length; i++ ) {
									var v = scope.itemsData[ item.name ]["availableValues"][ i ].trim();
									scope.itemsData[ item.name ]["availableValues"][ i ] = { name: v, value: v };
								};
								return Promise.resolve( true );
							break;
							case 4:
								return scope.appModel.getDictionaryDataForField( item.dictID, item.dictFieldID )
								.then( function( data ) {
									
									scope.itemsData[ item.name ]["availableValues"] = data;
									return Promise.resolve( true );
								} )
							break;
							default:
								return Promise.resolve( true );
							break
							
						} 
						
					} )
					.then( function( res ) {
						
						$( "#" + scope.id + "_WaitingContainer" ).css( "display" , "none" );
						$( "#" + scope.id + "_CommonContainer" ).css( "display" , "block" );
						return Promise.resolve( true );
					} )
					.caught( function( err ) {
						$( "#" + scope.id + "_WaitingContainer" ).html( "<b style='color: red;'>Error: " + err.message + "</b>" );
					} )
					.finally( function() {
						$timeout( function() { scope.$apply(); }, 10 );
					} );
				} else {
					$timeout( function() {
						$( "#" + scope.id + "_WaitingContainer" ).css( "display" , "none" );
						$( "#" + scope.id + "_CommonContainer" ).css( "display" , "block" ); 
						scope.$apply(); 
					}, 10 );
			}
			} );
			scope.changeValue = function(){
				scope.appScope.dirty = true;
				if( scope.changeValueCallBack ) {
					scope.changeValueCallBack.call();
				}
			};
			
			scope.addValue  = function(){
				var obj = {}, value = scope.definition.valueTemplate;
				
				_.forEach( Object.keys( scope.itemsData ), function( key ) {
					var v = scope.itemsData[key].value;
					value = value.replace('{'+ key.trim() +'}', ( v ) ? v : '' );
					obj[ key ] = v;
				} );
				scope.ngModel.values.push( { "value" : value, "obj" : obj } );
				scope.changeValue();
				$timeout( function() { scope.$apply(); }, 10 );
			};
			
			scope.deleteItemValue = function( index ) {
				
				var i = 0;
				for( i = 0; i < scope.ngModel.values.length; i++ ) {
					if( i == index ) {
						delete scope.ngModel.values[ i ];
						scope.ngModel.values.splice( i, 1 );
						scope.changeValue();
						break;
					}
				}
				$timeout( function() { scope.$apply(); }, 10 );
			};
			
			scope.valueRowclick = function( obj ) {
				
				_.forEach( Object.keys( obj ), function( key ) {
					scope.itemsData[ key ].value = obj[ key ];
				} )
				$timeout( function() { scope.$apply(); }, 10 );
			};
			
		}
	}
} ] )