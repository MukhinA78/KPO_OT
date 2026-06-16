var app = angular.module( 'myApp', ['MavAngularDirectives'] );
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
					'height': (newValue.h - 270),
					'overflow-x': 'hidden',
					'overflow-y': 'auto'
				};
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	}
})
.directive( "liveSearchSelect", ["$compile", "$timeout", function ( $compile, $timeout ) {
	return {
		restrict: 'E',
		replace: true,
		scope: {
			width: '=?',
			blur: '&ngBlur',
			ngModel: '=?',
			ngChange: '&',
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
		templateUrl:	"../img/sscommon/openlinks/liveSearchSelect.html",
		link: function ( scope, element, attrs, controller ) {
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
				if( scope.results ) {
					var item = scope.results[scope.selectedIndex];
					
					if( item ) {
						var name = item[scope.recordFieldName];
						var val = item[scope.recordFieldValue];
						var img = item[scope.recordFieldImg];
						scope.selectedImg = img;
						angular.element(elementName).val( name );
						angular.element(elementId).val( val );
						scope.ngModel = val;
						setTimeout( function() {
							scope.ngChange();
						} );
						angular.element(elementId).focusout();
					}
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
				var ret = {};
				if( getInternetExplorerVersion() > 0 ) {
					ret = { x: xPosition, y: yPosition - ( window.pageYOffset || document.body.scrollTop ) - scrollPosMC - scrollPosW };
					return ret
				} else {
					ret = { x: xPosition, y: yPosition -  - scrollPosMC - scrollPosW };
					return ret;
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
			/** FIND THE PARENT MODAL TO APPEND TO, OTHERWISE APPEND TO BODY **/
			var parentElement = /*document.getElementsByClassName( "modal-dialog" )[0] || */document.body;
			parentElement.appendChild(searchPopup[0]);
		}
	};
} ] );

app.controller('settingsCtrl', function($scope, $timeout ) {
	
	var scopeBody = {
		settings : [],
		changed : false,
		key : null,
		wPopUpWindow : null,
		existsClassifications : gvars.existsClassifications,
		selectFolder: function( key, pref, description, subtype ){
			if( key ){
				pref+=key;
			}
			$scope.isError = false;
			if( !$scope.wPopUpWindow ) {
				var windowWidth = 600,
					windowHeight = 440,
					dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
					dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
					screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
					screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
					leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
					toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
				var onlyTypes = (subtype)?"&selectScreen=%7B"+subtype+"%7D" : ""
				$scope.wPopUpWindow = window.open( gvars.url + "?func=ll&objAction=targetBrowse&headerLabel=" + description + 
						onlyTypes +
						"&formname=SettingsForm" +
						"&fieldprefix=" + pref,
						'',
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				if ( !$scope.eventInterval ) {
					$scope.eventInterval = window.setInterval( function() {
						try {
							if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow .closed ) {
								window.clearInterval( $scope.eventInterval );
								
								var containerNodeID = (SettingsForm[ pref + '_ID' ]) ? SettingsForm[ pref + '_ID' ].value:null;
								var containerNodeName = (SettingsForm[ pref + '_Path' ]) ? SettingsForm[ pref + '_Path' ].value:null;
								var templateItem = _.find( $scope.settings, { "$$hashKey": key } );
								$scope.currentRow = templateItem;
								if( templateItem ) {
									templateItem.folderID = containerNodeID;
									templateItem.folderName = containerNodeName;
								}
								if( containerNodeID ) {
									$scope.getContainerSubType( containerNodeID )
									.then( function( value ){
										if( value ) {
											$scope.currentRow.subType = value;
										}
									} )
									.caught( function( err ) {
										$scope.modalScope.alert( "Error", err.message, "error");
									} )
									.finally( function(){
										setTimeout( function() { $scope.$apply(); } );
									} )
								}
								$scope.eventInterval = null;
								$scope.wPopUpWindow = null;
							}
						}
						catch (e) {
						}
					}, 300);
				}
			} else {
				$scope.modalScope.alert( "Error", "Window already open.", "error");
			}
		},
		
		getContainerSubType : function( id ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"sscommon.getNodeSubType",
					"id"	:	id
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					return res.value
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		
		deleteopenLinkDataRow: function( keyX, keyY ) {
			var rowY, rowX = _.find( $scope.settings, { "$$hashKey" : keyX } );
			if( rowX ) {
				rowY = _.find( rowX.openLinkData, { "$$hashKey" : keyY } );
				if( rowY ) {
					_.remove( rowX.openLinkData, { "$$hashKey" : keyY } );
					setTimeout( function(){ 
						$scope.$apply();
					} )
				}
			}
		},
		
		deleteRow : function( key ) {
			
			setTimeout( function(){
				var row = _.remove( $scope.settings, { "$$hashKey":key } );
				setTimeout( function(){ 
					$scope.$apply();
				} )
			}, 200 );
		},
		
		addConditions: function( key ) {
			var row = _.find( $scope.settings, { "$$hashKey": key } );
			if( row ) {
				row.openLinkData.push( {
					
				} );
			}
		},
		
		addFolder : function() {
			$scope.settings.push( {
				folderID: null,
				subType: null,
				folderName:null,
				openLinkData: [],
				changed:false
			} );
		},
		
		changeObjType : function( keyX, keyY, subType ) {
			var RowY, rowX = _.find( $scope.settings, { "$$hashKey": keyX } );
			if( rowX ) {
				rowY = _.find( rowX.openLinkData, { "$$hashKey": keyY } );
				$scope.modalScope.loading("Please wait...");
				$scope.getCmdTypeAndSignature( rowY.subtype )
				.then( function( res ) {
					rowY.cmdTypes = res.cmds;
					$scope.modalScope.close();
				} )
				.caught( function( err ){
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function(  ){
					setTimeout( function(){ $scope.$apply(); } );
				} )
			}
		},
		
		changeCmdType : function( keyX, keyY, cmdType, subType ) {
			var RowY, rowX = _.find( $scope.settings, { "$$hashKey": keyX } );
			if( rowX ) {
				rowY = _.find( rowX.openLinkData, { "$$hashKey": keyY } );
				$scope.modalScope.loading("Please wait...");
				$scope.getCmdTypeAndSignature( rowY.subtype )
				.then( function( res ) {
					rowY.signatures = res.signatures[ cmdType ]
					$scope.modalScope.close();
				} )
				.caught( function( err ) {
					$scope.modalScope.alert( "Error", err.message, "error");
				} )
				.finally( function() {
					setTimeout( function(){ $scope.$apply(); } );
				} )
			}
		},
		
		getCmdTypeAndSignature : function( subType ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"		:	"sscommon.getCmdTypeAndSignature",
					"subtype"	:	subType
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					return res.data
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		
		saveSettings : function() {
			var newObj = $.extend( true, [], $scope.settings );
			var res = {};
			_.forEach( newObj, function( item ) {
				
				if( item['$$hashKey'] ) {
					delete item['$$hashKey'];
				}
				if( item.folderID ) {
					res[ item.folderID.toString() ] = {
						folderID: item.folderID,
						folderName: item.folderName,
						openLinkData:[]
					}
					if( item.openLinkData.length ) {
						_.forEach( item.openLinkData, function( litem ) {
							if( litem['$$hashKey'] ) {
								delete litem['$$hashKey'];
							}
							if( litem['cmdTypes'] ) {
								delete litem['cmdTypes'];
							}
							if( litem['signatures'] ) {
								delete litem['signatures'];
							}
							
							res[ item.folderID.toString() ].openLinkData.push( {
								subtype: ( litem.subtype ) ? parseInt( litem.subtype ) : null,
								cmdtype: ( litem.cmdtype ) ? litem.cmdtype : '',
								signature: ( litem.signature ) ? litem.signature : '',
								classification: ( litem.classification ) ? litem.classification : 0,
								cascading: ( litem.cascading ) ? litem.cascading : false
							} );
						} )
					}
				}
			} );
			
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"sscommon.saveOpenLinkSettings",
					"data" : JSON.stringify( res )
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Data successfuly saved.", "message");
				} else {
					throw new Error( res.errMsg )
				}
			} )
		},
		init : function() {
			$scope.isError = false;
			$scope.changed = false;
			$scope.settings = [];
			$scope.availableObjectTypes = ( gvars.availableObjectTypes ) ? gvars.availableObjectTypes : [];
			var settingsKeys = [];
			if( gvars.data ) {
				settingsKeys = Object.keys( gvars.data );
			}
			return Promise.map( settingsKeys, function( key ) {
				return Promise.map( gvars.data[ key ].openLinkData, function( lkey ) {
					
					return $scope.getCmdTypeAndSignature( lkey.subtype )
					.then( function( lres ) {
						var i;
						for( i = 0; i<gvars.data[ key ].openLinkData.length; i++) {
							
							if( gvars.data[ key ].openLinkData[ i ].subtype == lkey.subtype ){
								gvars.data[ key ].openLinkData[ i ]['cmdTypes'] = lres.cmds;
								
								gvars.data[ key ].openLinkData[ i ]['signatures'] = lres.signatures[ gvars.data[ key ].openLinkData[ i ].cmdtype ];
							}
						}
						return true
					} )
				} )
				.then( function( res ) {
					$scope.settings.push( gvars.data[ key ] )
					return true
				} )
			} )
			.then( function() {
				
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function(){ $scope.$apply(); } );
			} )
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
});

