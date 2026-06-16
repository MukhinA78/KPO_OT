var ___mod = angular.module( "DirectivesAttributes3", ["ng"] );
function getDirMObj( $compile, $timeout ) {
	return {
		restrict: 'AE',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			changeValueCallBack:'&',
			imgPrefix:'=?',
			modalScope:'=?',
			appModel:'=?',
			appScope:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/multipleDictionaryAttr.html",
		link: function ( scope, element, attrs, controller ) {
			scope.popupTemplate = "../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/dictionaryCascadeMultipleAttrPopUp.html";
			scope.visible = false;
			scope.loadingDisplayValue = false;
			scope.prefix = ( scope.prefix ) ? scope.prefix : '';
			scope.controllerInstances = {};
			scope.selectedRows = [];
			scope.selectedValuesRows = [];
			scope.activeTab = 'Data';
			scope.columns = null;
			scope.panelsIds = [
				{ pan : scope.prefix + "_DataPartContent_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1], con : 'CommonSettingsCtrl' },
				{ pan : scope.prefix + "_ValuesPartContent_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1], con : 'DCSettingsCtrl' }
			];
			
			angular.element( document ).ready(function() {
				let _id = scope.prefix + "_AttrDisplay_" + scope.ngModel.categoryKey[ 0 ] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1];
				scope.valueElement = document.getElementById( _id );
				scope.valueElement.onfocus = scope.onFocus;
				scope.valueElement.onblur = scope.onBlur;
			} )
			if( scope.appScope && scope.appScope.allAttrs ) {
				let o;
				for( o of Object.keys( scope.appScope.allAttrs ) ) {
					let b = o.split(',');
					let oCatID = parseInt( b[ 0 ].slice( 1, b[ 0 ].length ) ); 
					if( oCatID == scope.ngModel.categoryKey[ 0 ] ){
						let i;
						for( i of scope.appScope.allAttrs[ o ].Children ) {
							if( i.ID == scope.ngModel.ID && !i.instance ) {
								i.instance = scope;
							}
						}
					}
				}
			}
			//scope.imgPrefix = gv.imgPrefix;
			scope.loadingHide = false;
			scope.pupUpIsCreated = false;
			
			scope.addSelectedValues = function(){
				
				if( !(scope.selectedRows && scope.selectedRows.length > 0 ) ){
					scope.modalScope.alert( "", "No values selected.", "warning" );
					return;
				}
				scope.modalScope.loading( "Please wait." );
				let _vals = JSON.stringify( scope.selectedRows );
				_vals = _vals.replace("[", "{");
				_vals = _vals.replace("]", "}");
				return scope.appModel.putValuesToMDictValue( scope.ngModel.values[ 0 ], scope.ngModel.DictionaryID, null, _vals, null )
				.then( function( res ) {
					scope.modalScope.close();
					scope.renderDisplayValue();
				} )
				.caught( function( err ) {
					scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function(){
					$timeout( () => scope.$apply(), 10 );
				} )
			};
			
			scope.addAllSelectedValues = function() {
				
				scope.oldElementFocus.focus();
				scope.modalScope.loading( "Please wait." );
				return scope.appModel.putValuesToMDictValue( scope.ngModel.values[ 0 ], scope.ngModel.DictionaryID, scope.filteredDataSql, null, null )
				.then( function( res ) {
					scope.modalScope.close();
					scope.renderDisplayValue();
				} )
				.caught( function( err ) {
					scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function(){
					$timeout( () => scope.$apply(), 10 );
				} )
			};
			
			scope.deleteAllSelectedValues = function() {
				
				scope.oldElementFocus.focus();
				scope.modalScope.loading( "Please wait." );
				return scope.appModel.delSelectedValues( scope.ngModel.values[0], null, scope.filteredValuesDataSql, scope )
				.then( function( res ) {
					if( !res.ok ) {
						throw new Error( res.errMsg )
					}
					$( "#"+ scope.prefix + "_ValuesGrid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
					.jsGrid('loadData');
					$( "#"+ scope.prefix + "_ValuesGrid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
					.focus();
					scope.modalScope.close();
					scope.renderDisplayValue();
				} )
				.caught( function( err ) {
					scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function(){
					$timeout( () => scope.$apply(), 10 );
				} )
			};
			
			scope.returnHistoricalData = function() {
				scope.oldElementFocus.focus();
				scope.modalScope.loading( "Please wait." );
				return scope.appModel.returnHistoryData( scope.ngModel.values[0] )
				.then( function( res ) {
					if( res.ok ) {
						$( "#"+ scope.prefix + "_ValuesGrid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
						.jsGrid('loadData');
						$( "#"+ scope.prefix + "_ValuesGrid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
						.focus();
						scope.modalScope.close();
						scope.renderDisplayValue();
					}
				} )
				.caught( function( err ) {
					scope.modalScope.alert( "Error", err.message, "error" );
				} )
				.finally( function(){
					$timeout( () => scope.$apply(), 10 );
				} )
			};
			
			scope.delSelectedValues = function() {
				if( scope.selectedValuesRows > 0 ) {
					scope.modalScope.loading( "Please wait." );
					return scope.appModel.delSelectedValues( scope.ngModel.values[0], scope.selectedValuesRows, null, scope )
					.then( function( res ) {
						if( !res.ok ) {
							throw new Error( res.errMsg )
						}
						$( "#"+ scope.prefix + "_ValuesGrid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
						.jsGrid('loadData');
						scope.modalScope.close();
						scope.renderDisplayValue();
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function(){
						$timeout( () => scope.$apply(), 10 );
					} )
				} else {
					scope.modalScope.alert( "Error", "No values selected.", "Warning" );
				}
			};
			
			scope.tabClick = function( panelId ) {
				scope.oldElementFocus = document.activeElement;
				if( panelId == 'ValuesPartContent' ) {
					scope.activeTab = 'Values';
				};
				if( panelId == 'DataPartContent' ) {
					scope.activeTab = 'Data';
				};
				panelId = scope.prefix + "_" + panelId + "_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1];
				$timeout( function() {
					var i;
					for ( i = 0; i < scope.panelsIds.length; i++ ) {
						var pan_id = scope.panelsIds[i].pan;
						if( pan_id !== panelId ){
							$("#" + pan_id ).removeClass( "active" );
							$("#c_" + pan_id ).addClass("hidden");
							//gv.controllerInstances[ scope.panelsIds[i].con ].isActive = false;
						} else {
							$("#" + pan_id  ).addClass( "active" );
							$("#c_" + pan_id ).removeClass( "hidden" );
							//gv.controllerInstances[ scope.panelsIds[i].con ].isActive = true;
							//gv.controllerInstances[ scope.panelsIds[i].con ].init();
						}
					};
					if( scope.activeTab == 'Values' ) {
						if( !scope.valuesGrid ) {
							
							$timeout( () => {
								
								$( "#" + scope.prefix + "_ValuesGrid_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
								.jsGrid( scope.appModel.getDataGridObjForMAttrValues( scope.columns, scope ) );
								$(".jsgrid-grid-header").attr("style", "overflow-y:scroll!important;overflow-x:hidden!important");
							}, 20 );
						}
						$timeout( () => {
							scope.valuesGrid =  
							$( "#"+ scope.prefix + "_ValuesGrid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
							.jsGrid('loadData');
						} );
					}
					if( scope.activeTab == 'Data' ) {
						$timeout( () => {
							scope.valuesGrid =  
							$( "#"+ scope.prefix + "_Grid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
							.jsGrid('loadData');
						} );
					}
				}, 20 );
			};
			
			document.addEventListener( 'click', function(e) {
				var element = $(e.target )[0];
				var found = false;
				while ( element ) {
					if( element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ||
						element.id == scope.prefix + "_AttrDisplay_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				
				if( !found ) {
					scope.visible = false;
					$timeout( () => { scope.$apply(); return }, 10 );
				}
			}, true );
			
			document.addEventListener('scroll', function(e) {
				//Horizontal scroll
				var element = $(e.target )[0];
				var found = false;
				while ( element ) {
					if( element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ||
						element.id == scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				
				if( found ) {
					return
				}
				
				$( scope.valueElement ).blur();
				scope.visible = false;
				$timeout( () => { scope.$apply(); return }, 10 );
			}, true );
			
			scope.$watch( "visible", function( newValue, oldValue ) {
				
				scope.width = element[0].clientWidth;
				var offset = scope.appModel.getPosition( element[0] );
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			} );
			
			scope.onBlur = function ( e ) {
				
				var element = $(e.relatedTarget )[0];
				var found = false;
				while ( element ) {
					
					if( element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ){
						found = true;
						break;
					}
					element = element.parentElement;
				}
				if( found ) {
					$( $( e.relatedTarget )[0]).on( 'blur', function( e ) {
						scope.valueElement.onblur(e);
					} );
				} else {
					scope.visible = false;
					$timeout( () => { scope.$apply(); return }, 10 );
				}
			};
			scope.renderDisplayValue = function() {
				
				scope.loadingDisplayValue = true;
				return scope.appModel.getMDictDisplayValue( scope.ngModel, scope, scope.ngModel.values[ 0 ] )
				.then( function( res ) {
					scope.loadingDisplayValue = false;
				} )
				.caught( function( err ) {
					console.log( err.message );
				} )
			};
			scope.onFocus = function( e ) {
				scope.oldElementFocus = document.activeElement;
				let _id = scope.prefix + "_AttrDisplay_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1];
				document.getElementById(_id).focus();
				if( scope.readonly ) {
					return
				}
				if( scope.pupUpIsCreated ) {
					$timeout( () => {scope.visible = true; scope.$apply();}, 10 );
				} else {
					
					// if was't click on popup list.
					scope.visible = true;
					return scope.appModel.getTableColumns( scope )
					.then( function( res ) {
						scope.pupUpIsCreated = true;
						scope.columns = res.data.columns;
						scope.loadingHide = true;
						for( i = 0; i < scope.columns.length; i++) {
							
							if( scope.columns[i]['name'] != 'Attr_RecordID' ) {
								scope.columns[i]['width'] = '30px';
							}
							
							scope.columns[i]['itemTemplate'] = function( value ) { 
								return "<div title='" + value + "' style='width 200px;'>" + value + "</div>" 
							};
							
							scope.columns[i]['headerTemplate'] = function() { 
								return "<div title='" + args[1].title + "' style='font-weight:bold;width 200px;'>" + args[1].title + "</div>" 
							};
							if( i > 0 && scope.columns.length < 4 ) {
								
								scope.columns[i]['width'] = '100%';
							}
						}
						if( !scope.grid || !_.isEqual( JSON.stringify(scope.oldColumns), JSON.stringify(scope.columns) ) ) {
							scope.oldColumns = scope.columns;
							$timeout( () => {
								
								$( "#" + scope.prefix + "_Grid_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] )
								.jsGrid( scope.appModel.getDataGridObjForMAttr( scope.columns, scope ) );
								$(".jsgrid-grid-header").attr("style", "overflow-y:scroll!important;overflow-x:hidden!important");
							}, 20 );
						} else {
							$timeout( () => {
								scope.grid =  
								$( "#"+ scope.prefix + "_Grid_" +  + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" +scope.ngModel.categoryKey[1] ).jsGrid('loadData');
							}, 20 );
						}
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function(){
						$timeout( () => scope.$apply(), 10 );
					} )
				}
			};
			$("#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).remove();
			var template =	"<div ng-include=\"'" + scope.popupTemplate + "'\"></div>";
			var searchPopup = $compile( template )( scope );
			var parentElement = /*document.getElementsByClassName( "modal-dialog" )[0] ||*/ document.body; 
			parentElement.appendChild(searchPopup[0]);
			
			$timeout( function() {
				if( !scope.ngModel.values[ 0 ] ) {
					return scope.appModel.getNewMDictValue()
					.then( function( val ) {
						scope.ngModel.values[ 0 ] = val;
						if( scope.changeValueCallBack ) {
							scope.changeValueCallBack.call();
						}
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function(){
						$timeout( () => scope.$apply(), 10 );
					} )
					//scope.loadingDisplayValue = true;
					/*return scope.appModel.getDictionaryData( scope.ngModel, scope, scope.ngModel.values[ 0 ] )
					.then( function( res ) {
						scope.loadingDisplayValue = false;
					} )
					.caught( function( err ) {
						console.log( err.message );
					} )
					*/
				} else if( scope.ngModel.values[ 0 ] && scope.ngModel.displayValue ) {
					
				} else if( scope.ngModel.values[ 0 ] && !scope.ngModel.displayValue ) {
					scope.renderDisplayValue();
				}
			} );
		}
	}
};
___mod.directive( "multipleDictionary", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return getDirMObj( $compile, $timeout );
} ] )
___mod.directive( "multipleCascadeDictionary", ["$compile", "$timeout", function ( $compile, $timeout ) {
	var mdir = angular.copy( getDirMObj( $compile, $timeout ) );
	//...
	var oldLink = mdir.link;
	mdir.link = function( scope, element, attrs, controller ) {
		var retVal = oldLink.apply( oldLink, arguments );
		// your added code here
		if( scope.appScope && scope.appScope.allCascadeDictionariesAttributes ) {
			
			for( i of scope.appScope.allCascadeDictionariesAttributes ) {
				if( i.categoryKey[0] == scope.ngModel.categoryKey[0] && 
					i.categoryKey[1] == scope.ngModel.categoryKey[1] && 
					scope.ngModel.ID == i.ID && !i.instance ) {
					
					i.instance = scope;
				}
			}
		}
		return retVal;
	}
	return mdir;
} ] );