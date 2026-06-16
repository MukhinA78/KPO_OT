var app = angular.module('myApp', ['MavAngularDirectives']);
app.config(['$compileProvider', function ($compileProvider) { 
	$compileProvider.debugInfoEnabled(false); 
}]);
app.directive('maincontent', function ($window) {
	return function (scope, element) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function ( newValue, oldValue ) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {	  
				 return {
					 'width': '100%',
					 'height': ( newValue.h - 275 ),
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind('load', function( e ){ 
			scope.$apply();
		});
	};
});

app.directive('datacontent', function ($window) {
	return function (scope, element) { 
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function ( newValue, oldValue ) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {	  
				 return {
					'width': '100%',
					'height': ( newValue.h - 315 ),
				 };
			};
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});
app.directive('datacontent1', function ($window) {
	return function (scope, element) { 
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch( scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {	  
				return {
					'width': '100%',
					'height': ( newValue.h - 355 ),
				 };
			};
		}, true )
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});
app.directive('datacontent2', function ($window) {
	return function (scope, element) { 
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {
				return {
					'width': '100%',
					'height': ( newValue.h - 340 ),
				};
			};
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	};
});

app.directive( "liveSearchRequest", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			liveSearchCallback: '&',
			liveSearchSelect: '=?',
			liveSearchSelectCallback: '&',
			blur: '&ngBlur',
			ngModel: '=?',
			blocked: '=',
			nameId: '@',
			liveSearchItemTemplate: '@',
			liveSearchWaitTimeout: '=?',
			liveSearchMaxResultSize: '=?',
			recordModel: '=?',
			liveSearchMaxlength: '=?',
			liveSearchQuery: '=',
			placeholder: "@"
		},
		require: 'ngModel',
		template:	"<div>" +
					"	<input type='hidden' ng-model='id'/>" +
					"	<input type='text' ng-model='name' id='{{nameId}}' autocomplete='off' ng-disabled='blocked' placeholder='{{placeholder}}' ng-blur='blur' style='width:99%;'/>" +
					"</div>",
		link: function ( scope, element, attrs, controller ) {
			var timeout;
			
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			// attrs.ngModel will yield 'field.model'
			// scope.ngModel will contain the actual value of field.model
			// !!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
			
			scope.id = ( scope.ngModel && scope.ngModel.Perm_Group) ? scope.ngModel.Perm_Group:-1;//( scope.ngModel && scope.recordModel.fieldValue && scope.ngModel[scope.recordModel.fieldValue] ) ? scope.ngModel[scope.recordModel.fieldValue] : -1;
			scope.name = ( scope.ngModel && scope.ngModel.Perm_Group) ? gv_vars.existsUsersGroups[scope.ngModel.Perm_Group] : "";//( scope.ngModel && scope.recordModel.fieldName && scope.ngModel[scope.recordModel.fieldName] ) ? scope.ngModel[scope.recordModel.fieldName] : "";
			scope.results = [];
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
					scope.selectedChanged++;
					scope.visible = false;
					scope.$apply();
					return false;
				}
				//unmanaged code needs to force apply
				scope.$apply();
			};
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.selectedChangedWatch = scope.$watch("selectedChanged", function(){});
					scope.selectedChangedWatch(); //clear watch
					scope.visibleWatch = scope.$watch("visible", function(){});
					scope.visibleWatch(); //clear watch
					clearInterval(scope.posInterval);
					scope.visible = false;
					scope.selectedChanged++;
					scope.$apply();
					return;
				}, 300 );
			};
			
			elementName.onfocus = function (e) {
				
				scope.selectedChangedWatch = scope.$watch("selectedChanged", function( newValue, oldValue ) {
					var item = scope.results[scope.selectedIndex];
					
					if( item ) {
						if( attrs.liveSearchSelectCallback ) {
							
							var name = item[scope.recordModel.fieldName];
							var val = item[scope.recordModel.fieldValue];
							angular.element(elementName).val( name );
							angular.element(elementId).val( val );
							
							scope.ngModel[scope.recordModel.fieldName] = name;
							scope.ngModel['Perm_Group'] = val.toString();
							
							angular.element(elementId).focusout();
							scope.liveSearchSelectCallback.call();
						} else {
							if ( attrs.liveSearchSelect ) {
								element.val( item[ attrs.liveSearchSelect ] );
							}
							else {
								element.val(item);
							}
						}
					}
				});
				
				scope.visibleWatch = scope.$watch( "visible", function( newValue, oldValue ) {
					// very slowly if many items on page
					if(newValue === false) {
						return;
					}
					scope.width = element[0].clientWidth + 200;
					var offset = getPosition( element[0] );
					var top = offset.y + element[0].clientHeight + 1;
					var left = offset.x;
					scope.top = top + 'px';
					scope.left = left + 'px';
					scope.oldtop = top;
					scope.oldleft = left;
				} );
				
				scope.posInterval = setInterval( function() {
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
				
				var target = angular.element( elementName );
				// Set Timeout
				$timeout.cancel(timeout);
				// Set Search String
				var vals = target.val();
				
				vals = ( vals ) ? vals : ( scope.ngModel && scope.recordModel.fieldName && scope.ngModel[scope.recordModel.fieldName] ) ? scope.ngModel[scope.recordModel.fieldName] : "";
				var search_string = vals.trim();
				scope.liveSearchQuery = search_string;
				scope.$apply();
				$timeout( function () {
					var results = [];
					scope.liveSearchCallback.call( {key : ( scope.ngModel && scope.ngModel.$$hashKey ) ? scope.ngModel.$$hashKey : null, query : scope.liveSearchQuery} )
					.then( function ( dataArray ) {
						if ( dataArray ) {
							results = dataArray;//dataArray.slice( 0, ( scope.liveSearchMaxResultSize || 20 ) - 1);
						}
						scope.visible = true;
					} )
					.finally( function() {
						scope.selectedIndex = -1;
						scope.results = results.filter( function( elem, pos ) {
							return results.indexOf( elem ) == pos;
						} );
					} );
				} );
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
					scope.liveSearchCallback.call( { key : ( scope.ngModel && scope.ngModel.$$hashKey ) ? scope.ngModel.$$hashKey : '', query : scope.liveSearchQuery } )
					.then( function ( dataArray ) {
						if ( dataArray ) {
							results = dataArray;//dataArray.slice( 0, ( scope.liveSearchMaxResultSize || 20 ) - 1 );
						}
						scope.visible = true;
					})
					.finally( function() {
						scope.selectedIndex = -1;
						scope.results = results.filter( function( elem, pos ) {
							return results.indexOf( elem ) == pos;
						});
					});
				} );
			};
			
			var getPosition = function ( element ) {
				var xPosition = 0;
				var yPosition = 0;
				var scrollPosDataContent = $("#PersonelRegisterDataContent").scrollTop(),
					scrollPosMC = $("#PermissionMapScrollContainerID").scrollTop(),
					scrollPosMC1 = $("#EmployeeMapScrollContainerID").scrollTop(),
					scrollPosDataContent1 = $("#EmployeeRegisterDataContent").scrollTop(),
					scrollPosW = $(window).scrollTop();
					
				while ( element && !element.classList.contains( "modal-dialog" ) ) {
					xPosition += ( element.offsetLeft - element.scrollLeft + element.clientLeft );
					yPosition += ( element.offsetTop - element.scrollTop + element.clientTop );
					element = element.offsetParent;
				}
				
				if( getInternetExplorerVersion() > 0 ) {
					var _x = xPosition,
						_y = yPosition - ( 
							window.pageYOffset || document.body.scrollTop
							) - scrollPosMC - scrollPosMC1 - scrollPosDataContent - scrollPosDataContent1 - scrollPosW;
					return { x: _x, y: _y };
				} else {
					return { x: xPosition, y: yPosition - scrollPosMC- scrollPosMC1 - scrollPosW };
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
} ] );

app.makeMask = function ( nMask, mask ) {
	var outMask = {};
	var n;
	for ( n = 0; n <= ( nMask - 1 ); n++ ){
		if ( ( mask & 1 ) != 0 ) {
			outMask[  n.toString() ] = true;
		}
		mask = mask >> 1;
	}
	return outMask;
};

app.crackMask = function( m ) {
	var	mask = 0;
	_.forIn( m, function( val, key ) {
		if( val ){
			mask = mask | ( 1 << key );
		}
	});
	if ( mask == 0 ) {
		return { 'ok' : false, 'mask' : mask };
	} else {
		return { 'ok' : true, 'mask' : mask };
	}
};

app.controller( 'MainCtrl', function( $scope, $timeout, $controller ) {
	
	gv_vars.controllerInstances['MainCtrl'] = $scope;
	$scope.panelsIds = [
		
		{pan:'FTPStorage',con:'FTPStorageCtrl'},
		{pan:'XMLMappingPanel_a',con:'AttrsMapCtrl'},
		{pan:'XMLMappingPanelEmployee_a',con:'attrsEmployeeMapCtrl'},
		{pan:'XMLMappingPanel_d',con:'DictionariesMapCtrl'},
		{pan:'Agents',con:'AgentsCtrl'},
		{pan:'OldDataMigrate',con:'OldDataMigrateCtrl'},
		{pan:'PersonnelRegisterPanel',con:'PersonelRegisterCtrl'},
		{pan:'EmployeeRegisterPanel',con:'EmployeeRegisterCtrl'}];
	
	$scope.tabClick = function( panelId ) {
		var i;
		for (i=0; i < $scope.panelsIds.length; i++ ) {
			var pan_id = $scope.panelsIds[i].pan;
			if( pan_id !== panelId ){
				$("#" + pan_id ).removeClass( "active" );
				$("#c_" + pan_id ).addClass("hidden");
			} else {
				$("#" + pan_id  ).addClass( "active" );
				$("#c_" + pan_id ).removeClass( "hidden" );
				gv_vars.controllerInstances[$scope.panelsIds[i].con].init();
			}
		};
	};
} );