angular.module( "Directives", ["ng"] )
.directive('ngIf', function() {
	return {
		link: function( scope, element, attrs ) {
			if(scope.$eval(attrs.ngIf)) {
				// remove '<div ng-if...></div>'
				//element.replaceWith(element.children())
			} else {
				element.replaceWith('');
			}
		}
	}
})
.directive('maincontent', function ($window) {
	return function (scope, element) {
		scope.otFooterHeight = 200;
		var w = angular.element( $window );
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.bottomBlockHeight = 90;
			scope.styleShow = function () {
				return {
					'display': 'block'
				};
			};
			scope.styleHide = function () {
				return {
					'display': 'none'
				};
			};
			scope.style = function () {
				
				return {
					'width': ( newValue.w - 5 ),
					'height': ( newValue.h - scope.otFooterHeight ) + 15,
					'overflow-x': 'hidden',
					'overflow-y': 'auto'
				};
			};
			
			scope.leftPanel = function () {
				return {
					'overflow-x': 'hidden',
					'overflow-y': 'auto',
					'min-height':100,
					'height': ( newValue.h - scope.otFooterHeight - 60 )
				};
			};
			
			scope.rightPanel = function () {
				return {
					//'overflow-x': 'hidden',
					//'overflow-y': 'auto',
					'min-height':100,
					'min-width':scope.otFooterHeight,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			
			scope.rightBlock = function () {
				return {
					//'overflow-x': 'hidden',
					'overflow-y': 'auto',
					'height': ( newValue.h - scope.otFooterHeight - 26 ),
					'min-width':scope.otFooterHeight,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			scope.panelContainer = function () {
				return {
					'display': 'flex',
					'display': '-ms-flexbox',
					'overflow-x':'auto',
					'flex-direction': 'row',
					'border': '1px solid silver',
					'height':scope.windowHeight - scope.otFooterHeight,
					/* avoid browser level touch actions */
					'xtouch-action': 'none' 
				};
			};
			
			scope.bottomBlock = function () {
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				return {
					'overflow-y':'hidden',
					'overflow-x':'hidden',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':scope.bottomBlockHeight,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			
			scope.bottomBlockContent = function () {
				var needH = scope.bottomBlockHeight - 30;
				return {
					'overflow-y':'auto',
					'overflow-x':'hidden',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':needH,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			scope.rightsBlocks = function () {
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil( ( scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight )/2 ); 
				return {
					'overflow-y':'hidden',
					'overflow-x':'hidden',
					'min-height':'40px', 
					'padding':'0px 0px 0px 0px',
					'height':needH - 20, 
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
			scope.rightsBlocksHsContent = function () { 
				var rpanel = $( '#panel-right' );
				return {
					'overflow-y':'hidden',
					'overflow-x':'auto',
					'padding':'0px 0px 0px 0px',
					'width': rpanel.width() - 10
				};
			};
			scope.rightsBlocksContent = function () { 
				var rpanel = $('#panel-right'),
					rpH = rpanel.height();
				var	needH = Math.ceil( ( scope.windowHeight - scope.otFooterHeight - scope.bottomBlockHeight )/2 ) - 30;
				return {
					'overflow-y':'auto',
					'overflow-x':'auto',
					'min-height':'40px',
					'padding':'0px 0px 0px 0px',
					'height':needH - 20,
					'width': ( newValue.w - ( $("#templatesGrid").width() + $("#usersGrid").width() + 40 ) ),
				};
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e) { 
			scope.$apply();
		});
	};
})

.directive( "liveSearchSelect", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			width: '=?',
			blur: '&ngBlur',
			ngModel: '=?',
			blocked: '=',
			nameId: '@',
			itemTemplate: '@',
			liveSearchWaitTimeout: '=?',
			recordFieldName: '@',
			recordFieldValue: '@',
			recordFieldImg: '@',
			data: '=?',
			placeholder: "@"
		},
		require: 'ngModel',
		templateUrl:	"../img/kponotifications/main/directiveTemplates/liveSearchSelect.html",
		link: function ( scope, element, attrs, controller ) {
			var timeout;
			if( scope.data && scope.data.length > 0 ) {
				var obj = {};
				obj[ scope.recordFieldValue ] = scope.ngModel;
				var row = _.find( scope.data, obj );
				if( row ) {
					scope.id = row[ scope.recordFieldValue ];
					scope.name = row[ scope.recordFieldName ];
					scope.selectedImg = row[ scope.recordFieldImg ];
				}
			}
			scope.results = scope.data;
			scope.visible = false;
			scope.selectedIndex = -1;
			scope.selectedChanged = 0;
			scope.tagScope = scope;
			
			scope.select = function ( index ) {
				scope.selectedIndex = index;
				scope.visible = false;
			};
			
			var elementName = element.find('input')[1],
				elementId = element.find('input')[0];
			
			scope.isSelected = function ( index ) {
				return ( scope.selectedIndex === index );
			};
			
			scope.$watch("selectedChanged", function( newValue, oldValue ) {
				var item = scope.results[scope.selectedIndex];
				
				if( item ) {
					var name = item[scope.recordFieldName];
					var val = item[scope.recordFieldValue];
					var img = item[scope.recordFieldImg];
					scope.selectedImg = img;
					angular.element(elementName).val( name );
					angular.element(elementId).val( val );
					scope.ngModel = val;
					angular.element(elementId).focusout();
				}
			});
			
			scope.$watch( "visible", function( newValue, oldValue ) {
				
				if(newValue === false) {
					return;
				}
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
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.visible = false;
					scope.selectedChanged++;
					scope.$apply();
					return;
				}, 300 );
			};
			
			scope.collapse = function(){
				
				elementName.focus();
			}
			
			elementName.onfocus = function (e) {
				
				var target = angular.element( elementName );
				$timeout( function () {
					scope.results = scope.data;
					scope.visible = true;
					scope.selectedIndex = -1;
					scope.results = scope.results.filter( function( elem, pos ) {
						return scope.results.indexOf( elem ) == pos;
					} );
				}, scope.liveSearchWaitTimeout || 50);
			};
			
			var getPosition = function ( element ) {
				
				var xPosition = 20;
				var yPosition = 0;
				var scrollPosMC = $("#mCont").scrollTop(),
					scrollPosW = $(window).scrollTop();
				while ( element && !element.classList.contains( "modal-dialog" ) ) {
					xPosition += ( element.offsetLeft - element.scrollLeft + element.clientLeft );
					yPosition += ( element.offsetTop - element.scrollTop + element.clientTop );
					element = element.offsetParent;
				}
				if( getInternetExplorerVersion() > 0 ) {
					return { x: xPosition, y: yPosition - ( window.pageYOffset || document.body.scrollTop ) - scrollPosMC - scrollPosW };
				} else {
					return { x: xPosition, y: yPosition - scrollPosMC - scrollPosW };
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
			var itemTemplate = element.attr("item-template") || "{{result}}";
			var template =	"<div ng-show='visible'>" +
							"<ul " +
								"ng-style=\"{'top':top,'left':left,'width':width, 'max-height':250, 'overflow-x': 'hidden', 'overflow-y': 'auto'}\" " +
								"class='searchresultspopup'> " +
									"<li	ng-class=\"{ 'selected' : isSelected($index) }\" " +
									"		ng-click='select( $index )' " +
									"		ng-repeat='result in results'>" + itemTemplate + " " +
									"</li>" +
							"</ul>" +
							"</div>";
			var searchPopup = $compile( template )( scope );
			setTimeout( function(){
				
				/** FIND THE PARENT MODAL TO APPEND TO, OTHERWISE APPEND TO BODY **/
				var parentElement = document.getElementsByClassName( "modal-dialog" )[0] || document.body;
				parentElement.appendChild(searchPopup[0]);
			} )
		}
	};
} ] )
/*
Grid paginated and editable
*/
.directive( "mavEditableGrid", ["$compile", "$timeout", function ( $compile, $timeout ) {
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
		templateUrl: "../img/kpodocextension/BulkUploadUI/templates/grid.html",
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
				},
				popup_link : function (link) {
					window
						.open(link, '_blank')
						.focus();
				},
				popup_run : function (link, selectedRow) {
					if ( Number.isInteger(selectedRow.MasterID) ) {
						
						popup_callback(link,'');
					} else {
						alert("Please check documents ordering in the compound.");
					}
				},
				auto_close_window : function (link, selectedRow) {
					if ( Number.isInteger(selectedRow.CoverSheetID) ) {
						window
						.open(link, '_blank')
						.focus();
					} else {
						alert("Please check Cover sheet in the compound.");
					}
				},
				addCoverSheet: function( selectedRow ) {
					var masterID = selectedRow.MasterID;
					var coverID = selectedRow.CoverSheetID;
					$scope.modalScope.loading( "Please, wait.");
					if ( Number.isInteger(selectedRow.MasterID) && Number.isInteger(selectedRow.CoverSheetID) ) {
						return Promise.resolve( $.ajax( {
							type: "POST",
							url: gv.urlPrefix,
							data: {
								"func"	:	"kpodocex.AddCoverSheet",
								"MasterID": masterID,
								"CoverSheetID": coverID
							}
						} ) )
						.then( function( res ){
							if( res.ok ){
								$scope.modalScope.close();
								alert("Cover sheet merging is finished.");
								return res
							} else {
								$scope.modalScope.close();
								alert(res.errMsg);
								throw new Error( res.errMsg );
								
							}
						} )
						.caught( function( err ) {
							throw new Error( (err.message)?err.message:err.responseJSON.error );
							
						} )
					} else {
						alert("Please check Cover sheet and Master document in the compound.");
					}
				}
			};
			$timeout(function() {
				$scope = $.extend( $scope, ctrlBody);
			} );
			
		} ]
	}
} ] )
