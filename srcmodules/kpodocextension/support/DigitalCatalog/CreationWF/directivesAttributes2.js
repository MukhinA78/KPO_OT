angular.module( "DirectivesAttributes2", ["ng"] )

.directive( "userField", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			ngModel:'=?',
			prefix:'=?',
			datasource:'=',
			changeValueCallBack:'=',
			staticdata:'=?',
			modalScope:'=?',
			imgPrefix:'=?',
			appModel:'=?',
			appScope:'=?',
			readonly:'=?',
			dirty:'='
		},
		require: 'ngModel',
		templateUrl:	"../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/userFieldAttr.html",
		link: function ( scope, element, attrs, controller ) {
			scope.ugData = [];
			scope.loadProcess = false;
			scope.prefix = ( scope.prefix ) ? scope.prefix : '';
			scope.loadingDisplayValue = false;
			scope.popupTemplate = "../img/kpodocextension/DigitalCatalog/CreationWF/directiveTemplates/userFieldPopUp.html";
			scope.visible = false;
			scope.searchEl = null;
			
			scope.$watch( function() {}, function ( value ) {
				//Code you want to be run after rendering changes 
				scope.valueElement = element.find('input' )[0]; 
				scope.valueElement.onfocus = scope.onFocus;
				scope.valueElement.onblur = scope.onBlur;
			} );
			
			//scope.imgPrefix = gv.imgPrefix;
			scope.loadingHide = false;
			scope.pupUpIsCreated = false;
			
			if( scope.appScope && scope.appScope.allCascadeDictionariesAttributes ) {
				
				for( i of scope.appScope.allCascadeDictionariesAttributes ) {
					if( i.categoryKey[0] == scope.ngModel.categoryKey[0] && 
						i.categoryKey[1] == scope.ngModel.categoryKey[1] && 
						scope.ngModel.ID == i.ID && !i.instance ) {
						
						i.instance = scope;
					}
				}
			}
			
			if( scope.appScope && scope.appScope.allAttrs ) {
				let o;
				for( o of Object.keys( scope.appScope.allAttrs ) ) {
					let b = o.split(',');
					let oCatID = parseInt( b[0].slice( 1, b[0].length ) ); 
					if( oCatID == scope.ngModel.categoryKey[0] ){
						let i;
						for( i of scope.appScope.allAttrs[ o ].Children ) {
							if( i.ID == scope.ngModel.ID && !i.instance ) {
								i.instance = scope;
							} 
						}
					}
				}
			}
			
			scope.deleteValue = function(){
				if( scope.ngModel.values[0] ) {
					scope.appScope.dirty = true;
				}
				scope.ngModel.values = [];
				scope.ngModel.displayValue = "";
				if( scope.changeValueCallBack ) {
					scope.changeValueCallBack.call();
				}
				$timeout( () => {scope.$apply(); return;}, 10 );
			};
			
			document.addEventListener('scroll', function(e){
				if( e.target.parentNode.parentNode.parentNode.parentNode.parentNode.parentNode.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ) {
					return
				}
				$( scope.valueElement ).blur();
				scope.visible = false;
				$timeout( () => {scope.$apply(); return;}, 10 );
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
			
			scope.onBlur = function (e) {
				
				if ( e.srcElement === document.activeElement) return;
				
				scope.selectedIndex == -1;
				scope.pupUpIsCreated = false;
				var element = $(e.relatedTarget )[0];
				scope.searchData = "";
				
				if( scope.searchEl ) {
					scope.searchEl.val('');
				}
				var found = false;
				while ( element ) {
					
					if( element.id == scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] ) {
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
					$timeout( () => scope.$apply(), 10 );
				}
			};
			
			scope.showSearchWindow = function() {
				
			};
			
			scope.onFocus = function (e) {
				
				if ( e.srcElement !== document.activeElement) return;
				
				if( scope.readonly ) {
					return
				}
				scope.selectedIndex = -1;
				if( !scope.searchEl ) {
					
					scope.scrollEl = $( "#" + scope.prefix + 
							"_PopUp_" + scope.ngModel.categoryKey[0] + 
							"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] + "_ScrollContent");
					scope.searchEl = $( "#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] + "_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1] + "_searchField");
					
					scope.searchEl.on( "keydown", function ( e ) {
						
						//scope.scrollEl.scrollTop(50);
						if ( e.keyCode == 40 ) { //keydown
							if( scope.selectedIndex + 1 === scope.ugData.length ) {
								scope.selectedIndex = 0;
							} else {
								scope.selectedIndex++;
							}
						} else if ( e.keyCode == 38 ) { //keyup
							if( scope.selectedIndex === 0 ) {
								scope.selectedIndex = scope.ugData.length - 1;
							} else if( scope.selectedIndex == -1 ) {
								scope.selectedIndex = 0;
							} else { 
								scope.selectedIndex--;
							}
						} else if ( e.keyCode == 13 ) { //enter
							scope.visible = false;
							if( scope.selectedIndex > 0 ) {
								let i = 0;
								for( i = 0; i<scope.ugData.length; i++ ) {
									if( i == scope.selectedIndex ) {
										scope.selectUser( scope.ugData[ i ] );
										break;
									}
								}
							}
						} else if ( e.keyCode == 27 ) { //enter
							scope.visible = false;
							scope.selectedIndex = -1;
						} else {
							scope.selectedIndex = -1;
						}
						//unmanaged code needs to force apply
						$timeout( () => {scope.$apply();
							let sur = $(".selectedUserRow");
							if( sur && sur.length > 0 ) {
								let eh = scope.scrollEl.height(),
									st = sur.first().position().top,
									sth = sur.first().height();
								if( st > 10 ) {
									if( st > eh ) {
										scope.scrollEl.scrollTop( scope.scrollEl.scrollTop() + st + sth - eh );
									}
								} else {
									scope.scrollEl.scrollTop( scope.scrollEl.scrollTop() + st - eh )
								}
							}
						}, 10 );
					} );
					
				}
				
				if( scope.pupUpIsCreated ) {
					$timeout( () => {
						scope.visible = true;
						scope.$apply();
					}, 20 );
				} else {
					
					//if was't click on popup list.
					scope.visible = true;
					
					if( scope.staticdata ) {
						//scope.searchEl.delay(10).focus().select();
						scope.ugData = scope.staticdata;
						$timeout( () => {
							scope.$apply();
						} );
					} else {
						scope.getSearchContent('')
						.then( function( res ) {
							
							scope.visible = true;
							$timeout( () => {
								scope.$apply();
								scope.searchEl.delay(10).focus().select();
							}, 10 );
						} )
						.caught( function( err ) {
							scope.modalScope.alert( "Error", err.message, "error" );
						} )
					}
				}
			};
			
			scope.getSearchContent = function( v ) {
				
				if( scope.staticdata ) {
					let data = $.extend( true, [], scope.staticdata );
					let res = _.filter(data, function ( item ) {
						if ( item.name.toLowerCase() .includes( v.toLowerCase() ) ) {
							return true;
						};
					} );
					scope.ugData = res;
					return Promise.resolve( true );
				}
				
				scope.searchData = v;
				if( scope.datasource ) {
					return scope.appModel[scope.datasource]( scope.searchData, ( scope.ngModel.SelectGroup ) ? 1 : 0 )
					.then( function( res ) {
						
						scope.ugData = res;
						return Promise.resolve( true );
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function(){
						$timeout( () => scope.$apply(), 10 );
					} )
				} else {
					scope.loadProcess = true;
					return scope.appModel.getUG( scope.searchData, ( scope.ngModel.SelectGroup ) ? 1 : 0 )
					.then( function( res ){
						scope.ugData = res;
					} )
					.caught( function( err ) {
						scope.modalScope.alert( "Error", err.message, "error" );
					} )
					.finally( function(){
						scope.loadProcess = false;
						$timeout( () => scope.$apply(), 10 );
						
					} )
				}
			};
			
			scope.selectUser = function( row ) {
				
				let displayValue = row.Name;
				$( "#" + scope.prefix + "_Attr_" + scope.ngModel.categoryKey[0] + "_" + scope.ngModel.ID +  "_" + scope.ngModel.categoryKey[1]).val( displayValue );
				scope.ngModel.displayValue = displayValue;
				
				if( scope.ngModel.values[0] != row.id ) {
					scope.ngModel.values[0] = row.id;
					scope.appScope.dirty = true;
					if( scope.changeValueCallBack ) {
						scope.changeValueCallBack.call();
					}
					$timeout( () => scope.$apply(), 10 );
				}
				scope.ngModel.values[ 0 ] = row.id;
				scope.visible = false;
				$timeout( () => scope.$apply(), 10 );
			};
			
			$( "#" + scope.prefix + "_PopUp_" + scope.ngModel.categoryKey[0] +"_" + scope.ngModel.ID + "_" + scope.ngModel.categoryKey[1]).remove();
			
			var template = "<div ng-include=\"'" + scope.popupTemplate + "'\"></div>";
			var searchPopup = $compile( template )( scope );
			var parentElement = document.body; 
			parentElement.appendChild(searchPopup[0]);
			
			$timeout( function(){
				
				if( scope.ngModel.values[ 0 ] && !scope.ngModel.displayValue ) {
					scope.loadingDisplayValue = true;
					return scope.appModel.getUGData( scope.ngModel.values[ 0 ] )
					.then( function( res ) {
						if( res.length > 0 ) {
							scope.ngModel.displayValue = res[0].name;
						}
						scope.loadingDisplayValue = false;
					} )
					.caught( function( err ) {
						console.log( err.message );
					} )
				}
			} );
		}
	};
} ] );