angular.module( "MavAngularDirectives", ["ng"] )
.directive('ieSelectFix', ['$document',
	function($document) {
	
		return {
			restrict: 'A',
			require: 'ngModel',
			link: function(scope, element, attributes, ngModelCtrl) {
				var isIE = $document[0] && $document[0].attachEvent;
				if (!isIE) { return; }
				
				var control = element[0];
				//to fix IE8 issue with parent and detail controller, we need to depend on the parent controller
				scope.$watch(attributes.ieSelectFix, function() {
					// setTimeout is needed starting from angular 1.3+
					setTimeout(function() {
						//this will add and remove the options to trigger the rendering in IE8
						var option = document.createElement("option");
						control.add(option,null);
						control.remove(control.options.length-1);
					}, 0);
				});
			}
		}
	}
] )
.directive( 'ngIf', function() {
	return {
		link: function(scope, element, attrs) {
			if( scope.$eval( attrs.ngIf ) ) {
				// remove '<div ng-if...></div>'
				//element.replaceWith(element.children())
			} else {
				element.replaceWith( '' )
			}
		}
	}
})
.directive( 'ngOnkeyup', function() {
	return {
		restrict: 'A',
		scope: {
		  func: '&ngOnkeyup'
		},
		link: function( scope, elem, attrs ) {
		  elem.bind( 'keyup', scope.func );
		}
	};
})
.directive( 'numbersOnly', function () {
	return {
		require: 'ngModel',
		link: function (scope, element, attr, ngModelCtrl) {
			function fromUser( text ) {
				if (text) {
					var transformedInput = text.replace( /[^0-9]/g, '' );
					if ( transformedInput !== text ) {
						ngModelCtrl.$setViewValue( transformedInput );
						ngModelCtrl.$render();
					}
					return transformedInput;
				}
				return undefined;
			}
			ngModelCtrl.$parsers.push(fromUser);
		}
	};
})
.directive( "mavModalDialog", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			id:"@",
			headerText:"@", 
			imgPrefix:"@",
			classPrefix:"@",
			contentTemplate:"@",
			footerTemplate:"@",
			eHeight:"@",
			eWidth:"@",
			click1:"&",
			newTemplateName:"=",
			newTemplateDescription:"="
		},
		templateUrl: "../img/sscommon/js/libs/custom/templates/modalDialog.html",
		link: function ( scope, element, attrs, controller ) {
			
			element.bind('click', function() {
				scope.click1( { data : [ scope.newTemplateDescription, scope.newTemplateName] } );
			}); 
			scope.closeTopWindow = function() {
				angular.element( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			}
			angular.element( document ).ready( function() {
				$( "#" + scope.id + "_content" ).draggable( { handle:".popup_block_header_text" } );
				scope.marginTop		=	-1 * scope.eHeight/2;
				scope.marginLeft	=	-1 * scope.eWidth/2;
				scope.$apply();
			});
		}
	}
 } ] )
.directive( "modalMessage", ["$compile", "$timeout", function ( $compile, $timeout ) {
	 return {
		restrict: 'E',
		replace: true,
		scope: {
			directiveScope:"="
		},
		templateUrl: "../img/sscommon/js/libs/custom/templates/modalMessage.html",
		link: function ( scope, element, attrs, controller ) {
			scope.types = {'message':'message', 'error':'error', 'quest':'quest', 'loading':'loading', 'warning':'warning'};
			scope.firstshow = true;
			scope.directiveScope = scope;
			scope.isConfirm = false;
			
			scope.randomInt = function() {
				return Math.floor( Math.random() * 1000000 );
			};
			scope.id = "modal_" + scope.randomInt().toString() + "_" + ( new Date().getTime() ).toString();
			
			scope.alert = function( title, message, type ) {
				scope.title = title;
				scope.message = message;
				scope.isConfirm = false;
				scope.type = type;
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				if( scope.firstshow ){
					$( "#" + scope.id + '_popup').draggable( { handle:"#" + scope.id + '_header' } );
				}
				setTimeout( function() { scope.$apply(); } );
				scope.modMsgDialog	= document.getElementById( scope.id );
				return new Promise( function( resolve_fnc, reject ) {
					scope.modMsgDialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button') {
							return;
						}
						scope.modMsgDialog.removeEventListener( 'click', handleButtonClicks );
						$( "#" + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
						if (
							e.target.id === scope.id.toString() + '_okButton' ||
							e.target.id === scope.id.toString() + '_okButtonImg' ) {
							resolve_fnc( true );
						} else {
							resolve_fnc( false );
						}
					} );
				} );
			};
			
			scope.loading = function( message ) {
				scope.title = "";
				scope.message = message;
				scope.isConfirm = false;
				scope.type = "loading";
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				setTimeout( function() { scope.$apply(); } );
			};
			
			scope.copyToClipboard = function() {
				var $temp = $("<input>");
				$("body").append($temp);
				$temp.val( scope.message ).select();
				document.execCommand( "copy" );
				$temp.remove();
			};
			
			scope.confirm = function( title, message, type ) {
				scope.title = title;
				scope.message = message;
				scope.isConfirm = true;
				scope.type = type;
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				if( scope.firstshow ){
					$( "#" + scope.id + '_popup').draggable( { handle:"#" + scope.id + '_header' } );
				}
				setTimeout( function() { scope.$apply(); } );
				scope.modMsgDialog	= document.getElementById( scope.id );
				return new Promise( function( resolve_fnc, reject ) {
					scope.modMsgDialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button') {
							return;
						}
						scope.modMsgDialog.removeEventListener( 'click', handleButtonClicks );
						$( "#" + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
						if (
							e.target.id === scope.id.toString() + '_okButton' ||
							e.target.id === scope.id.toString() + '_okButtonImg' ) {
							resolve_fnc( true );
						} else {
							resolve_fnc( false );
						}
					});
				});
			};
			scope.close = function() {
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			};			
		}
	}
} ] )
.directive( "modalMessageHtml", ["$compile", "$timeout", function ( $compile, $timeout ) {
	 return {
		restrict: 'E',
		replace: true,
		scope: {
			directiveScope:"="
		},
		templateUrl: "../img/sscommon/js/libs/custom/templates/modalMessageHtml.html",
		link: function ( scope, element, attrs, controller ) {
			scope.types = {'message':'message', 'error':'error', 'quest':'quest', 'loading':'loading', 'warning':'warning', 'info':'info'};
			scope.firstshow = true;
			scope.directiveScope = scope;
			scope.isConfirm = false;
			
			scope.randomInt = function() {
				return Math.floor( Math.random() * 1000000 );
			};
			scope.id = "modal_" + scope.randomInt().toString() + "_" + ( new Date().getTime() ).toString();
			
			scope.alert = function( title, message, type ) {
				scope.title = title;
				scope.message = message;
				scope.isConfirm = false;
				scope.type = type;
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				if( scope.firstshow ){
					$( "#" + scope.id + '_popup').draggable( { handle:"#" + scope.id + '_header' } );
				}
				setTimeout( function() { scope.$apply(); } );
				scope.modMsgDialog	= document.getElementById( scope.id );
				return new Promise( function( resolve_fnc, reject ) {
					scope.modMsgDialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button') {
							return;
						}
						scope.modMsgDialog.removeEventListener( 'click', handleButtonClicks );
						$( "#" + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
						if (
							e.target.id === scope.id.toString() + '_okButton' ||
							e.target.id === scope.id.toString() + '_okButtonImg' ) {
							resolve_fnc( true );
						} else {
							resolve_fnc( false );
						}
					} );
				} );
			};
			
			scope.loading = function( message ) {
				scope.title = "";
				scope.message = message;
				scope.isConfirm = false;
				scope.type = "loading";
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				setTimeout( function() { scope.$apply(); } );
			};
			
			scope.copyToClipboard = function() {
				var $temp = $("<input>");
				$("body").append($temp);
				$temp.val( scope.message ).select();
				document.execCommand( "copy" );
				$temp.remove();
			};
			
			scope.confirm = function( title, message, type ) {
				scope.title = title;
				scope.message = message;
				scope.isConfirm = true;
				scope.type = type;
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeIn( 1 );
				if( scope.firstshow ){
					$( "#" + scope.id + '_popup').draggable( { handle:"#" + scope.id + '_header' } );
				}
				setTimeout( function() { scope.$apply(); } );
				scope.modMsgDialog	= document.getElementById( scope.id );
				return new Promise( function( resolve_fnc, reject ) {
					scope.modMsgDialog.addEventListener( 'click', function handleButtonClicks( e ) {
						if (	e.target.tagName !== 'IMG' && e.target.tagName !== 'img' &&
								e.target.tagName !== 'BUTTON' && e.target.tagName !== 'button') {
							return;
						}
						scope.modMsgDialog.removeEventListener( 'click', handleButtonClicks );
						$( "#" + scope.id ).css( { 'filter' : 'alpha(opacity=80)' } ).fadeOut( 1 );
						if (
							e.target.id === scope.id.toString() + '_okButton' ||
							e.target.id === scope.id.toString() + '_okButtonImg' ) {
							resolve_fnc( true );
						} else {
							resolve_fnc( false );
						}
					});
				});
			};
			scope.close = function() {
				$( "#" + scope.id ).css( { "filter" : "alpha(opacity=80)" } ).fadeOut( 1 );
			};			
		}
	}
} ] )
 .directive( "liveSearch", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			liveSearchCallback: '&',
			liveSearchSelect: '=?',
			liveSearchSelectCallback: '&',
			blur: '&ngBlur',
			ngModel: '=',
			blocked: '=',
			liveSearchItemTemplate: '@',
			liveSearchWaitTimeout: '=?',
			liveSearchMaxResultSize: '=?',
			liveSearchMaxlength: '=?',
			liveSearchQuery: '=',
			placeholder: "@"
		},
		require: 'ngModel',
		template:	"<div>" +
					"	<input type='hidden' ng-model='id'/>" +
					"	<input type='text' ng-model='name' ng-disabled='blocked' placeholder='{{placeholder}}' ng-blur='blur' style='width:99%;'/>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			var timeout;
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			// attrs.ngModel will yield 'field.model'
			// scope.ngModel will contain the actual value of field.model
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			scope.id = ( scope.ngModel && scope.ngModel.value ) ? scope.ngModel.value : -1;
			scope.name = ( scope.ngModel && scope.ngModel.name ) ? scope.ngModel.name : "";
			scope.results = [];
			scope.visible = false;
			scope.selectedIndex = -1;
			
			scope.select = function ( index ) {
				scope.selectedIndex = index;
				scope.visible = false;
			};
			
			var elementName = element.find('input')[1],
				elementId = element.find('input')[0];
			
			scope.isSelected = function ( index ) {
				return ( scope.selectedIndex === index );
			};
			
			scope.$watch("selectedIndex", function( newValue, oldValue ) {
				var item = scope.results[newValue];
				if( item ) {
					if( attrs.liveSearchSelectCallback ) {
						angular.element(elementName).val( item.name );
						angular.element(elementId).val( item.id );
						angular.element(elementId).focusout();
					} else {
						if ( attrs.liveSearchSelect ) {
							element.val( item[ attrs.liveSearchSelect ] );
						}
						else {
							element.val(item);
						}
					}
				}
				if ( 'undefined' !== element.controller( 'ngModel' ) ) {
					element.controller( 'ngModel' ).$setViewValue( item );
				}
				if( item && attrs.liveSearchSelectCallback ) {
					var value = scope.liveSearchSelectCallback.call( null, { items: scope.results, item: item.name } );
				}
			});
			
			scope.$watch( "visible", function( newValue, oldValue ) {
				if(newValue === false) {
					return;
				}
				scope.width = element[0].clientWidth;
				var offset = getPosition( element[0] );
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				scope.top = top + 'px';
				scope.left = left + 'px';
				scope.oldtop = top;
				scope.oldleft = left;
			} );
			
			setInterval( function() {  
				var offset = getPosition( element[0] );
				var top = offset.y + element[0].clientHeight + 1;
				var left = offset.x;
				var posChenged = false;
				if( scope.oldtop != top ) {
					scope.top = offset.y + element[0].clientHeight + 1 + 'px';
					scope.oldtop = top;
					posChenged = true;
				}
				if( scope.oldleft != left ) {
					scope.left = offset.x + 'px';
					posChenged = true;
				}
				if( posChenged ) {
					scope.$apply();
				}
			}, 50 ); 
			
			elementName.onkeydown = function ( e ) {
				//keydown
				if ( e.keyCode == 40 ) {
					if( scope.selectedIndex + 1 === scope.results.length ) {
						scope.selectedIndex = 0;
					} else {
						scope.selectedIndex++;
					}
				} else if ( e.keyCode == 38 ) { //keyup
					if( scope.selectedIndex === 0 ) {
						scope.selectedIndex = scope.results.length - 1;	
					} else if( scope.selectedIndex == -1 ) {
						scope.selectedIndex = 0;
					} else { 
						scope.selectedIndex--;
					}
				}
				//keydown or keyup
				if ( e.keyCode == 13 ) {
					scope.visible = false;
				}
				//unmanaged code needs to force apply
				scope.$apply();
			};
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.visible = false;
					scope.$apply();
					return;
				}, 300 );
			};
			
			elementName.onfocus = function (e) {
				var target = angular.element( elementName );
				// Set Timeout
				$timeout.cancel(timeout);
				// Set Search String
				var vals = target.val();
				vals = ( vals ) ? vals : ( scope.ngModel && scope.ngModel.name ) ? scope.name : "";
				var search_string = vals.trim();
				scope.liveSearchQuery = search_string;
				scope.$apply();
				$timeout( function () {
					var results = [];
					scope.liveSearchCallback.call( null, search_string )
					.then( function ( dataArray ) {
						if ( dataArray ) {
							results = dataArray.slice( 0, ( scope.liveSearchMaxResultSize || 20 ) - 1);
						}
						scope.visible = true;
					} )
					.finally( function() {
						scope.selectedIndex = -1;
						scope.results = results.filter( function( elem, pos ) {
							return results.indexOf( elem ) == pos;
						} );
					} );
				}, scope.liveSearchWaitTimeout || 100);
			};
			elementName.onkeyup = function (e) {
				if ( e.keyCode == 13 || e.keyCode == 37 || e.keyCode == 38 || e.keyCode == 39 || e.keyCode == 40 ) {
					return false;
				}
				var target = angular.element( elementName );
				// Set Timeout
				$timeout.cancel( timeout );
				// Set Search String
				var vals = target.val();
				vals = ( vals ) ? vals : ( scope.ngModel && scope.ngModel.name ) ? scope.name : "";
				var search_string = vals.trim();
				scope.liveSearchQuery = search_string;
				scope.$apply();
				timeout = $timeout(function () {
					var results = [];
					scope.liveSearchCallback.call( null, search_string )
					.then( function ( dataArray ) {
						if ( dataArray ) {
							results = dataArray.slice( 0, ( scope.liveSearchMaxResultSize || 20 ) - 1 );
						}
						scope.visible = true;
					})
					.finally( function() {
						scope.selectedIndex = -1;
						scope.results = results.filter( function( elem, pos ) {
							return results.indexOf( elem ) == pos;
						});
					});
				}, scope.liveSearchWaitTimeout || 100);
			};
			
			var getPosition = function ( element ) {
				var xPosition = 0;
				var yPosition = 0;
				while ( element && !element.classList.contains( "modal-dialog" ) ) {
					xPosition += ( element.offsetLeft - element.scrollLeft + element.clientLeft );
					yPosition += ( element.offsetTop - element.scrollTop + element.clientTop );
					element = element.offsetParent;
				}
				if( getInternetExplorerVersion() > 0 ) {
					return { x: xPosition, y: yPosition - ( window.pageYOffset || document.body.scrollTop ) };
				} else {
					return { x: xPosition, y: yPosition };
				}
			};
			function getInternetExplorerVersion() {
				// Returns the version of Internet Explorer or a -1
				// (indicating the use of another browser).
				var isChrome = !!window.chrome && !!window.chrome.webstore;
				if( isChrome ) {
					return -1;
				} else {
					// Opera 8.0+
					var isOpera = (!!window.opr && !!window.opr.addons) || !!window.opera || navigator.userAgent.indexOf(' OPR/') >= 0;
					// Firefox 1.0+
					var isFirefox = typeof InstallTrigger !== 'undefined';
					// Safari 3.0+ "[object HTMLElementConstructor]" 
					var isSafari = Object.prototype.toString.call(window.HTMLElement).indexOf('Constructor') > 0 || (function (p) { return p.toString() === "[object SafariRemoteNotification]"; })(!window['safari'] || window['safari'].pushNotification);
					// Internet Explorer 6-11
					var isIE = /*@cc_on!@*/false || !!document.documentMode;
					// Edge 20+
					var isEdge = !isIE && !!window.StyleMedia;
					// Chrome 1+
					var isChrome = !!window.chrome && !!window.chrome.webstore;
					// Blink engine detection
					var isBlink = (isChrome || isOpera) && !!window.CSS;
					return 1;
				}
				return rv;
			};
			var itemTemplate = element.attr("live-search-item-template") || "{{result}}";
			var template =	"<ul ng-show='visible' " +
								"ng-style=\"{'top':top,'left':left,'width':width}\" " +
								"class='searchresultspopup'> " +
									"<li	ng-class=\"{ 'selected' : isSelected($index) }\" " +
									"		ng-click='select($index)' " +
									"		ng-repeat='result in results'>" + itemTemplate + " " +
									"</li>" +
							"</ul>";
			var searchPopup = $compile( template )( scope );
			/** FIND THE PARENT MODAL TO APPEND TO, OTHERWISE APPEND TO BODY **/
			var parentElement = document.getElementsByClassName( "modal-dialog" )[0] || document.body; 
			parentElement.appendChild(searchPopup[0]);
		}
	};
} ] )
/*
Grid
*/
.directive( "mavGrid", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {  
			columns: '=',
			rows: '=',
			typeid: '@',
			doselect: '&',
			datachanged: '=',
			directiveScope:'=',
			messages:'='
		},
		templateUrl: "../img/sscommon/js/libs/custom/templates/grid.html",
		link: function ( scope, element, attrs, controller ) {
			
			if( !scope.messages ) {
				scope.messages = {};
			}
			if( !scope.messages['warning'] ) {
				scope.messages['warning'] = "Warning";
			}
			if( !scope.messages['dataChangeContinue'] ) {
				scope.messages['dataChangeContinue'] = "Data changed. Continue?";
			}
			scope.directiveScope = scope;
			scope.defaultRows = scope.rows;
			element.find('tbody').bind('click', function() {
				if( scope.datachanged ) {
					if ( confirm("Data changed. Continue?") ) {
						scope.doselect( { data : scope.selectedRow } );
						scope.prewSelectedRowKey =  scope.selectedRowKey
					} else {
						scope.selectedRowKey = scope.prewSelectedRowKey;
						var objR = _.find( scope.rows, {'$$hashKey':scope.selectedRowKey} )
						scope.selectedRow = objR;
						setTimeout( function() { scope.$apply(); } );
					}
				} else {
					scope.doselect( { data : scope.selectedRow } );
					scope.prewSelectedRowKey =  scope.selectedRowKey
				}
			} )
		},
		controller: ["$scope", function( $scope ) {
			var ctrlBody = {
				selectedRowKey : null,
				prewSelectedRowKey : null,
				order : 'desc',
				checkOddRow : function( index, selected ) {
					if( !selected ){
						if( index%2 ){
							return true
						} else {
							return false
						}
					} else {
						return false;
					}
				},
				changeFilteredValue : function() {
					$scope.rows = $scope.defaultRows;
					var searchRes = [];
					_.map( $scope.rows, function( row ) {
						var ch = _.include( row.name.toUpperCase(), $scope.filteredValue.toUpperCase() );
						if( ch ) {
							searchRes.push( row );
						}
					}, "name" );
					$scope.rows = searchRes;
					setTimeout( function() { $scope.$apply(); } );
				},
				rowClick : function( row ) {
					var action = function( row ) {
						$scope.selectedRowKey = row.$$hashKey;
						var objR = _.find( $scope.rows, {'$$hashKey':$scope.selectedRowKey} )
						$scope.selectedRow = objR;
					}
					if( $scope.datachanged ) {
						$scope.datachanged = false;
						$scope.modalScope.confirm( $scope.messages.warning, $scope.messages.dataChangeContinue, "warning")
						.then( function ( res ) {
							if( res ){
								$scope.datachanged = false;
								action( row );
							} else {
								$scope.datachanged = true;
							}
						} )
					} else {
						action( row )
					}
				},
				rowUnSelect : function() {
					$scope.selectedRowKey = null;
					$scope.selectedRow = null;
					setTimeout( function() { $scope.$apply(); } );
				},
				sort : function( col ){
					if( $scope.order == 'desc' ){
						$scope.order = 'asc';
					} else {
						$scope.order = 'desc'
					}
					$scope.rows =_.sortByOrder( $scope.rows, [ col["id"] ],[$scope.order]);
					setTimeout( function() { $scope.$apply(); } );
				}
			};
			$timeout(function() {
				$scope = $.extend( $scope, ctrlBody);
			} );
			
		} ]
	}
} ] )
.directive( 'nfsTree', function() {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			selectmodel: '=selectionData',
			ngModel: '='
		},
		require: 'ngModel, selectmodel',
		template: '<nfs-node ng-repeat="c in ngModel.children" cnode="c"></nfs-node>',
		controller: [ "$scope", function( $scope ) {
		}]
	};
} )
.directive( 'nfsNode', function( $compile ) {
	return {
		restrict: 'E',
		replace: true,
		transclude: true,
		scope: {
			node: '=cnode',
			selectmodel: '='
		},
		template:	'<li style="list-style-type:none;">' +
					'	<table width="100%">' +
					'		<tr>' +
					'			<td width="20">' +
					'				<span ng-click="toggleVisibility(node)"> ' +
					'				{{ ( node.childrenHide && node.children ) ? "+" : ( node.children ) ? "-" : "*" }}' +
					'				</span>' +
					'			</td>' +
					'			<td width="16">' +
					'				<img	width="20" height="20"' +
					'				ng-src="{[{ node.image.data }]}"' +
					'				class="md-avatar" alt="{[{ node.projectame }]}">' +
					'			</td>' +
					'			<td width="16">' +
					'				<nfs-tree-checkbox ng-model="node.checked" ng-click="checkNode(node)">' +
					'				</nfs-tree-checkbox>' +
					'			</td>' +
					'			<td ng-click="selectOneProjectAction($event, node._id )">' +
					'				<span ng-bind="node.projectname"></span>' +
					'			</td>' +
					'		</tr>' +
					'	</table>' +
					'</li>',
		link: function(scope, element, attr, ctrl, transclude) {
			/*
			 * Here we are checking that if current node has children then compiling/rendering children.
			 */
			if (scope.node && scope.node.children && scope.node.children.length > 0) {
				var childNode = $compile( scope.nodeTemplate )(scope);
				element.append(childNode);
			}
			scope.$on( 'expandNode', function( ev, $nodeScope, $node ){
				if ( $nodeScope.node && $nodeScope.node.children && $nodeScope.node.children.length > 0 ) {
					var childNode = $compile( $nodeScope.nodeTemplate )($nodeScope);
					element.append( childNode );
					$nodeScope.childNodes.push( childNode );
					if( $node.checked ) {
						$nodeScope.checkNode( $node );
					}
				}
			});
			scope.$on( 'collapseNode', function( ev, $nodeScope, $node ) {
				_.forEach( $nodeScope.childNodes, function( node ) {
					node.remove();
					$nodeScope.childNodes.shift(); // remove first element
				} )
			});
		},
		controller: ["$scope", function( $scope ) {
			$scope.nodeTemplate =	'<ul  style="list-style-type:none;" ng-if="!node.childrenHide">' +
									'<nfs-tree ng-model="node" selectmodel="selectmodel">' +
									'</nfs-tree></ul>';
			$scope.childNodes=[];
			$scope.selectedChildNodes=[];
			$scope.expandNodeEvent = function( node ) {
				$scope.$broadcast( 'expandNode', $scope, node );
			};
			$scope.collapseNodeEvent = function( node ) {
				$scope.$broadcast( 'collapseNode', $scope, node );
			};
			$scope.selectOneProjectAction = function( ev, id ) {
				app['ugScope'].selectOneProjectAction( ev, id );
			};
			$scope.removeChildOfSelection = function( node, initialNode ) {
				if( node.children ) {
					_.forEach( node.children, function( el ) {
						 $scope.removeChildOfSelection( el, initialNode );
					} );
				} 
				if( initialNode['_id'] !== node['_id'] ) {
					_.remove( $scope.selectmodel, function( item ) {
						return item['_id'] === node['_id'];
					} );
				}
			};
			$scope.toggleVisibility = function( node ) {
				if ( node.children ) {
					if( node.childrenHide ) {
						return commonFuncs.getChildrenProjectsData( node['_id'] )
						.then( function( result ) {
							if( result.ok ) {
								node.childrenHide = false;
								node.children = result.data;
								$scope.expandNodeEvent( node );
							}
						} )
					} else {
						$scope.removeChildOfSelection( node, node );
						node.childrenHide = true;
						node.children = new Array();
						$scope.collapseNodeEvent( node );
					}
				}
			};
			$scope.setSelection = function( selectednode ) {
				if ( !selectednode.checked ) {
					selectednode['checked'] = false;
				}
				if ( selectednode && selectednode.checked === true ) {
					var f = _.find( $scope.selectmodel, {
						'_id': selectednode['_id']
					} );
					if ( !f ) {
						$scope.selectmodel.push( selectednode );
					};
				} else {
					_.remove( $scope.selectmodel, function( item ) {
						return item['_id'] === selectednode['_id'];
					} );
				}
			};
			$scope.getParentData = function(selectednode) {
				var findObj = null;
				_.forEach( $scope.selectmodel, function( selItem ) {
					var obj = _.find( selItem.children, {
						'_id': selectednode['_id']
					} );
					if ( obj ) {
						findObj = selItem;
					}
				});
				if ( findObj ) {
					return findObj;
				} else {
					return null;
				}
			};
			$scope.getCheckedChildren = function(nodes) {
				var res = _.find( nodes, {
					'checked': true
				} );
				return res;
			};
			/*
			* Here We are marking check/un-check all the nodes.
			*/ 
			$scope.checkNode = function(selectednode) {
				var parent = $scope.getParentData( selectednode );
				if	( ( parent && parent.checked &&
					( selectednode.children &&
						selectednode.children.length > 0 && 
						$scope.getCheckedChildren( parent.children ) ) &&
						!selectednode.checked ) ||
						( parent && parent.checked && $scope.getCheckedChildren( parent.children ) ) ) {
						
					selectednode['checked'] = true;
					checkChildren( selectednode, selectednode.checked );
				} else {
					$scope.setSelection( selectednode );
					if ( selectednode.checked != undefined ) {
						var has_child = angular.isArray( selectednode.children );
						if (has_child = true) {
							checkChildren( selectednode, selectednode.checked );
						}
					}
				};
				function checkChildren( c, check ) {
					$scope.setSelection( c );
					angular.forEach( c.children, function( c ) {
						c.checked = check;
						$scope.setSelection( c );
						if ( c.children && c.children.length > 0 ) {
							_.forEach(selectednode.children, function( child ) {
								checkChildren( child, check );
							} )
						}
					});
				};
			};
		}]
	};
})
.directive('nfsTreeCheckbox', function() {
	return {
		restrict: 'E',
		replace: true,
		transclude: true,
		scope: {
			name: '@',
			ngModel: '=',
			ngClick: '@',
			ngDisabled: '=',
			label: '@'
		},
		template: function(elem, attr) {
			return	'<md-input-container class="md-inline" style="height:10px !important; margin-top:0px; !important; margin-left:5px !important;">' +
					'	<md-checkbox ng-model="ngModel" ng-click="ngClick" ng-disabled="ngDisabled" aria-label="{{label}}" class="md-primary">' +
					'		<ng-transclude></ng-transclude>' +
					'	</md-checkbox>' +
					'</md-input-container>'
		}
	};
});