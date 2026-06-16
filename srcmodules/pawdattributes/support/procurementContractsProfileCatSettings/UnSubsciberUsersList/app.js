var app = angular.module('myApp', ['MavAngularDirectives']);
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
			
			scope.id = ( scope.ngModel && scope.recordModel.fieldValue && scope.ngModel[scope.recordModel.fieldValue] ) ? scope.ngModel[scope.recordModel.fieldValue] : -1;
			scope.name = ( scope.ngModel && scope.recordModel.fieldName && scope.ngModel[scope.recordModel.fieldName] ) ? scope.ngModel[scope.recordModel.fieldName] : "";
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

			scope.$watch("selectedChanged", function( newValue, oldValue ) {
				var item = scope.results[scope.selectedIndex];
				
				if( item ) {
					if( attrs.liveSearchSelectCallback ) {
					
						var name = item[scope.recordModel.fieldName];
						var val = item[scope.recordModel.fieldValue];
						angular.element(elementName).val( name );
						angular.element(elementId).val( val );
						
						scope.ngModel[scope.recordModel.fieldName] = name;
						scope.ngModel[scope.recordModel.fieldValue] = val.toString();
						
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
			} );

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
					scope.selectedChanged++;
					scope.visible = false;
					//scope.$apply();
					return false;
				}
				//unmanaged code needs to force apply
				scope.$apply();
			};
			
			elementName.onblur = function (e) {
				setTimeout(function() {
					// if was't click on popup list.
					scope.visible = false;
					scope.selectedChanged++;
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
				
				vals = ( vals ) ? vals : ( scope.ngModel && scope.recordModel.fieldName && scope.ngModel[scope.recordModel.fieldName] ) ? scope.ngModel[scope.recordModel.fieldName] : "";
				var search_string = vals.trim();
				scope.liveSearchQuery = search_string;
				scope.$apply();
				$timeout( function () {
					var results = [];
					scope.liveSearchCallback.call( scope.ngModel.$$hashKey, scope.liveSearchQuery )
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
					scope.liveSearchCallback.call( scope.ngModel.$$hashKey, scope.liveSearchQuery )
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
				}, scope.liveSearchWaitTimeout || 100);
			};
			
			var getPosition = function ( element ) {
				var xPosition = 0;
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
					return { x: xPosition, y: yPosition - scrollPosMC - scrollPosW  };
					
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

app.directive('maincontent', function ($window) {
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
					 'height': ( newValue.h - 280 )
				 };
			};
		}, true);		
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){ 
			scope.$apply();
		});
	};
});

app.controller( 'customersCtrl', function( $scope, $timeout ) {
	
	$scope.settings = [];
	$scope.changed = false;
	$scope.wPopUpWindow = null;
	$scope.modalScope = null;
	$scope.userRecordModel = {'fieldValue':'userID', 'fieldName':'userName'};
	$scope.query = "";
	$scope.getUsers = function( query ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.getUsers",
				"query" : 	query
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return res.data;
			} else {
				return null;
			}
		} );
	};
	
	
	$scope.mySearchCallback = function ( key, query ) {
		var row = _.find( $scope.settings, { "$$hashKey":key } );
		if( row ) {
			
			return $scope.getUsers( query  )
			.then( function( data ) {
				return data;
			} )
			.finally( function() {
				setTimeout(function(){ $scope.$apply(); });
			} )
		}
	};
	
	$scope.mySearchSelectCallback = function ( key, value, name ) {
		
		var item,i = 0, row;
		for( i = 0; i<$scope.settings.length;i++ ){
			item = $scope.settings[i];
			if( item.$$hashKey == key ){
				row = item;
			}
		}
		if( row ){
			for( i = 0; i<$scope.settings.length;i++ ){
				item = $scope.settings[i];
				if( item.userID == value && item.$$hashKey != key ){
					row.userID = null;
					row.userName = null;
					var prefix = "User_" + key;
					$("#" + prefix + "_Name").val( null);
					$scope.modalScope.alert( translates.message, "User (" + name + ") has already been added to list.", "error");
				}
			}
		}
	};
	
	$scope.addSettingsRow = function() {
	
		$scope.settings.unshift( { "userID" : null,"userName" : null } );
		$scope.changed = true;
		setTimeout( function(){ 
			var prefix = "User_" + $scope.settings[0].$$hashKey;
			//$("#" + prefix + "_Name").focus();
		}, 100 );
		
	};
	
	$scope.deleteSettingsRow = function( key ) {
		var row = _.remove($scope.settingsData, { "$$hashKey":key } );
		$scope.settingsForm.$valid = true;
		$scope.changed = true;
	};
	
	$scope.deleteUserRow = function( setingKey ){
		var i = 0, setting;
		for( i = 0; i < $scope.settings.length; i++ ){
			setting = $scope.settings[i];
			if( setting['$$hashKey'] === setingKey ) {
				var row = _.remove( $scope.settings, { "$$hashKey":setingKey } );
				$scope.changed = true;
				break;
			}		
		};
	};
	
	$scope.submitSettings = function() {
		if( $scope.settingsForm.$valid ) {
			$scope.settingsForm.$valid = true;
			var setting, group;
			var i, j;
			
			// clear no valid data
			
			for( i = $scope.settings.length - 1; i>=0; i-- ){
				setting = $scope.settings[i];
				if( !setting['userID'] || !setting['userName'] ) {
					_.remove( $scope.settings, function(currentObject) {
						return currentObject.$$hashKey === setting['$$hashKey'];
					});
				}
			};
			var newObj = $.extend(true, [], $scope.settings );
			
			// delete $$hashKey
			
			for( i = newObj.length - 1; i>=0; i-- ) {
				setting = newObj[i]; 
				if( setting ){
					if( setting['$$hashKey'] ) {
						delete setting['$$hashKey'];
					}
				};
			};
			
			$scope.saveData( newObj );
			$scope.changed = false;
		} else {
			$scope.modalScope.alert( translates.message, "There are blank fields on the form.", "error")
		}
	};
	
	$scope.saveData = function( data ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.saveUnSubsciberUsersSettings",
				"data" : JSON.stringify( ( data )? data: [] )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.changed = false;
				setTimeout( function(){ 
					$scope.modalScope.alert( translates.message, translates.successfullySaved );
				}, 200 );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function(){
				$scope.modalScope.alert( translates.message, err.message );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$scope.refreshData = function() {
		$timeout(function() {
			$scope.init();
		});
	};
	
	$scope.selectUser = function( prefix, settingsKey ) {
		
		prefix = prefix + "_" + settingsKey;
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + translates.SelectUserXLATEMsg + 
					"&NoGroups=TRUE" + 
					"&formname=settingsForm" + 
					"&fieldprefix=" + prefix, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							var	val		=	$("#" + prefix + "_ID").val(),
								name	=	$("#" + prefix + "_Name").val();
								
							if( val && name ) {
								var isAlreadyAdded = false;
								_.forEach( $scope.settings, function( setting ) {
									if( setting.userID === val ){
									
										$scope.modalScope.alert( translates.message, "User (" + name + ") has already been added to list.", "error");
										isAlreadyAdded = true;
										$("#" + prefix + "_Name").val( null);
									}
								} );
								if( !isAlreadyAdded ) {
									_.forEach( $scope.settings, function( setting ) {
										if( setting.$$hashKey === settingsKey ){
										
											setting.userID = val;
											setting.userName = name;
										}
									} );
									$scope.dataChange = true;
								}
							};
							setTimeout(function(){ $scope.$apply(); });
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch ( e ) {
						$scope.modalScope.alert( translates.message, e.message, "error");
					}
					wPopUpWindow = null;
				}, 300 );
			}
		} else {
			$scope.modalScope.alert( translates.message, "Window already open.", "message")
		}
	};
	$scope.getSettings = function(){
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.getUnSubsciberUsersSettings"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return ( res.data ) ? res.data : [];
			} else {
				return [];
			}
		} )
	};
	
	$scope.init = function() {
		$scope.changed = false;		
		$scope.modalScope.loading( "Waiting..." );
		return $scope.getSettings()
		.then( function( settings ){
			$scope.settings = settings;
		} )	
		.caught( function( err ) {
			setTimeout( function() {
				$scope.modalScope.alert( translates.message, err.message, "error" )
			}, 200 );
		} )
		.finally( function() {
			$scope.modalScope.close();
			setTimeout( function(){ 
				$scope.$apply();
			}, 200 );
		} )
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
});