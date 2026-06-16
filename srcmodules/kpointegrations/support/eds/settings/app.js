var app = angular.module( 'myApp', ['MavAngularDirectives'] );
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
					'width': '90%',
					'height': ( newValue.h - 273 ),
				};
			};
			scope.styleDataContent = function () {
				 return {
					 'width': '100%',
					 'height': ( newValue.h - 316 ),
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
app.controller( 'settingsCtrl', function( $scope, $http, $timeout, $q ) {
	var scopeBody = {
		gv : gv,
		data: gv.data,
		agentID : 9070,
		agentView : gv.img + 'kpointegrations/eds/settings/agent.html',
		selectOtObject : function( pref, subtype, description ) {
			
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
				
				$scope.wPopUpWindow = window.open( $scope.gv.url + "?func=ll&objAction=targetBrowse&headerLabel=" + description + 
						"&selectScreen=%7B"+subtype+"%7D" + 
						"&formname=configForm" + 
						"&fieldprefix=" + pref, 
						'', 
						'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
				if ( !$scope.eventInterval ) {
					$scope.eventInterval = window.setInterval( function() {
						try {
							if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
								window.clearInterval( $scope.eventInterval );
								
								$scope.data[pref+'_ID'] = (configForm[ pref + '_ID' ])?configForm[ pref + '_ID' ].value:null;
								$scope.data[pref+'_Path'] = (configForm[ pref + '_Path' ])?configForm[ pref + '_Path' ].value:null;
								
								$timeout( ()=>$scope.$apply() );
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
		
		prepareData: function( obj ) {
			obj.rootfolder_ID = parseInt( obj.rootfolder_ID );
			obj.printFormsFolder_ID = parseInt( obj.printFormsFolder_ID );
			return obj
		},
		
		saveAgentSettings : function( d, h, m ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: $scope.gv.url,
				data: {
					"func"		:	"sscommon.saveAgentSchedule",
					'agentID'	:	$scope.agentID,
					'userID'	:	1000,
					'agentName'	:	'EDS Remove Print Forms',
					'dayMask'	:	d,
					'hourMask'	:	h,
					'minuteMask':	m,
					'enabled'	:	( $scope.data.agent.agentEnabled ) ? 1 : 0
				}
			} ) )
			.then( function( res ) {
				return res;
			} )
		},
		save : function() {
			
			var newObj = $.extend( true, {}, $scope.data );
			
			newObj = $scope.prepareData( newObj );
			
			if( newObj.agent.DMask ) {
				newObj.agent.DMask = app.crackMask( newObj.agent.DMask ).mask;
			};
			
			if( newObj.agent.HMask ) {
				newObj.agent.HMask = app.crackMask( newObj.agent.HMask ).mask;
			};
			
			if( newObj.agent.MMask ) {
				newObj.agent.MMask = app.crackMask( newObj.agent.MMask ).mask;
			};
			
			$scope.modalScope.loading( "Waiting..." );
			return $scope.saveAgentSettings( newObj.agent.DMask, newObj.agent.HMask, newObj.agent.MMask )
			.then( function( res ) {
				if( res.ok ) {
					return Promise.resolve( $.ajax( {
						type: "POST",
						url	: gv.url,
						data:{
							"func" : "kpointegration.EDSSettingsUpdate",
							"data" : JSON.stringify( newObj )
						}
					} ) )
					.then( function( res ) {
						
						return res;
					} )
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.then( function( res ) {
				
				if( res.ok ) {
					$scope.modalScope.close();
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				$timeout( () => { $scope.$apply(); } );
			} )
		},
		init : function() {
			$scope.data.agent = {
				agentEnabled: ( $scope.gv.data && $scope.gv.data.agent && $scope.gv.data.agent.agentEnabled) ? $scope.gv.data.agent.agentEnabled : false,
				DMask : ( $scope.gv.data && $scope.gv.data.agent && $scope.gv.data.agent.DMask ) ? app.makeMask( 7, $scope.gv.data.agent.DMask ) : app.makeMask( 7, 0 ),
				HMask : ( $scope.gv.data && $scope.gv.data.agent && $scope.gv.data.agent.HMask ) ? app.makeMask( 24, $scope.gv.data.agent.HMask ) : app.makeMask( 24, 0 ),
				MMask : ( $scope.gv.data && $scope.gv.data.agent && $scope.gv.data.agent.MMask ) ? app.makeMask( 12, $scope.gv.data.agent.MMask ) : app.makeMask( 12, 0 )
			};
			$timeout( ()=>$scope.$apply() );
		}
	}
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody );
			$scope.init();
		}
	}, 10 );
} )