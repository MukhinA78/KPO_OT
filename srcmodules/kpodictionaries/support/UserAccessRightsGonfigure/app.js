var app = angular.module('myApp', ['MavAngularDirectives'] );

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
} );
app.controller('rightsCtrl', function($scope, $timeout, $http, $q  ) {
	var scopeBody = {
		gv : gv,
		settings : { rows:[] },
		clickPerm : function( key, key1, num ) {
			var row = _.find( $scope.settings.rows, { "$$hashKey": key } );
			if( row ) {
				$scope.__p = _.find( row.perms, { "$$hashKey": key1 } );
				if( $scope.__p ) {
					$timeout( () => {
						if( num == 1 && $scope.__p.permMask['1'] == false ) {
							$scope.__p.permMask['2'] = false;
							$scope.__p.permMask['3'] = false;
						} else {
							if( num == 2 && $scope.__p.permMask['2'] == true ) {
								$scope.__p.permMask['1'] = true;
							} else {
								if( num == 3 && $scope.__p.permMask['3'] == true ) {
									$scope.__p.permMask['1'] = true;
								}
							}
						}
						var maskData = $scope.crackMask( $scope.__p.permMask );
						$scope.__p.mask = ( maskData.ok ) ? maskData.mask : 0;
						$scope.$apply();
					} );
				}
			}
		},
		
		makeMask : function ( nMask, mask ) {
			var outMask = {};
			var n;
			for( n = 0; n <= ( nMask - 1 ); n++ ) {
				
				if( ( mask & 1 ) != 0 ) {
					outMask[ n.toString() ] = true;
				}
				mask = mask >> 1;
			}
			return outMask;
		},
		
		crackMask : function( m ) {
			var	mask = 0;
			_.forIn( m, function( val, key ) {
				if( val ) {
					mask = mask | ( 1 << key );
				}
			});
			if ( mask == 0 ) {
				return { 'ok' : false, 'mask' : mask };
			} else {
				return { 'ok' : true, 'mask' : mask };
			}
		},
		
		delPerm : function( key, key1 ) {
			var row = _.find( $scope.settings.rows, { "$$hashKey": key } );
			if( row ) {
				_.remove( row.perms, { "$$hashKey": key1 } );
				$timeout( () => { $scope.$apply(); } );
			}
		},
		
		deleteRule : function( key ) {
			_.remove( $scope.settings.rows, { "$$hashKey": key } );
		},
		
		addPerms: function( key ) {
			var row = _.find( $scope.settings.rows, { "$$hashKey": key } );
			if( row ) {
				row.perms.push( { permMask : $scope.makeMask( 3, 0 ), mask : 0 } );
				$timeout( () => { $scope.$apply(); } );
			}
		},
		
		addRule : function() {
			$scope.settings.rows.push( { perms: [] } );
			$timeout( () => { $scope.$apply(); } );
		},
		
		changeDictionary : function( value, key ) {
			var row = null;
			_.forEach( $scope.settings.rows, function( o ) {
				for ( var i = 0; i < $scope.settings.rows.length; i++ ) {
					if ( o.$$hashKey !== key && o.dictID == value ) {
						row = o;
						return null
					}
				}
				return null;
			} );
			
			if( row ){
				$scope.modalScope.alert( "Error", "Dictionary with ID = " + value +" already selected.", "error" );
				row.dictID = null;
			}
			$timeout( () => { $scope.$apply(); } );
		},
		saveSettings : function() {
			var k, i, newObj = $.extend( true, {}, $scope.settings );
			for( i = 0; i < newObj.rows.length; i++ ) {
				delete newObj.rows[ i ][ '$$hashKey' ];
				if( newObj.rows[ i ].perms.length > 0 ) {
					k = 0;
					for( k = 0; k < newObj.rows[ i ].perms.length; k++ ) {
						delete newObj.rows[ i ].perms[ k ][ 'permMask' ];
						delete newObj.rows[ i ].perms[ k ][ '$$hashKey' ];
					}
				}
			}
			$scope.modalScope.loading( "Waiting..." );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.url,
				data : {
					"func"	:	"kpodictionaries.saveUserAccessRightsSettings",
					"data"	:	JSON.stringify( newObj )
				}
				
			}) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Data successfully saved.", "message");
					return res
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
		},
		
		getDictionaries : function(){
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.url,
				data: {
					"func"	:	"kpodictionaries.getDictionaries"
				}
			}) )
			.then( function( res ){
				return res;
			} )
		},
		
		getSettings : function(){
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv.url,
				data: {
					"func"	:	"kpodictionaries.getUserAccessRightsSettings"
				}
			}) )
			.then( function( res ){
				return res;
			} )
		},
		
		selectGroup : function( key, key1 ) {
			if( !$scope.wPopUpWindow ) {
				var windowWidth = 600,
					windowHeight = 440,
					dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
					dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
					screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
					screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
					leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
					toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
				
				$scope.wPopUpWindow = window.open( $scope.gv.url + "?func=user.SelectUserDlg&DisplayUserName&title=" + "Select group" +
						"&NoUsers=TRUE" +
						"&formname=SettingsForm" +
						"&fieldprefix=newGroup_" + key1,
						'',
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				if ( !$scope.eventInterval ) {
					$scope.eventInterval = window.setInterval( function() {
						try {
							if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
								window.clearInterval( $scope.eventInterval );
								
								var val, name, row = _.find( $scope.settings.rows, { "$$hashKey" : key } );
								if( row ) {
									var obj = _.find( row['perms'], { "$$hashKey" : key1 } );
									if( obj ) {
										val		=	$("#newGroup_" + key1 + "_ID").val(),
										name	=	$("#newGroup_" + key1 + "_Name").val();
										obj["groupID"] = val;
										obj["groupName"] = name;
										$timeout( () => { $scope.$apply(); } );
									}
								}
								$scope.eventInterval = null;
								$scope.wPopUpWindow = null;
							}
						} catch ( e ) {
							if( console ) {
								console.log( e );
							}
						}
						wPopUpWindow = null;
					}, 300 );
				}
			};
			
			$timeout( () => { $scope.$apply(); } );
		},
		
		init : function() {
			if( !$scope.isInit ) {
				$scope.isInit = true;
				$scope.initData();
			}
		},
		
		initData : function() {
			
			$scope.modalScope.loading( "Waiting..." );
			return Promise.all( [ $scope.getSettings(), $scope.getDictionaries() ] )
			.spread( function( settings, dictionaries ) {
				
				$scope.dictionaries = dictionaries;
				
				let i = 0, k = 0, existrow;
				for( i = 0; i < settings.data.length; i++ ) {
					let exist = false;
					for( k = 0; k < $scope.settings.rows.length; k++ ) {
						
						if( $scope.settings.rows[ k ].dictID == settings.data[ i ].DictID ) {
							existrow = $scope.settings.rows[ k ];
							exist = true;
						}
					}
					if( !exist ) {
						
						$scope.settings.rows.push( {
							dictID : settings.data[ i ].DictID,
							perms : [ { 
								groupID: settings.data[ i ].GroupID,
								groupName: settings.data[ i ].GroupName,
								mask: settings.data[ i ].Mask,
								permMask:$scope.makeMask( 4, settings.data[ i ].Mask )
							} ] 
						} );
					} else {
						existrow.perms.push( { 
							groupID: settings.data[ i ].GroupID,
							groupName: settings.data[ i ].GroupName,
							mask: settings.data[ i ].Mask,
							permMask:$scope.makeMask( 4, settings.data[ i ].Mask )
						} );
					}
				}
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => { $scope.$apply(); } );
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
} );