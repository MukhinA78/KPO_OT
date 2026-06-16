var app = angular.module('myApp', ['MavAngularDirectives']);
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
        scope.$watch(scope.getWindowDimensions, function (newValue, oldValue) {
            scope.windowHeight = newValue.h;
            scope.windowWidth = newValue.w;
            scope.style = function () {      
            	 return {
                     'width': '100%',
                     'height': ( newValue.h - 315 ),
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
	
	$scope.gv = g_vars;
	
	$scope.getSettings = function() {
		
		return Promise.resolve( $.ajax( {
			type: "POST",				
			url: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpojoc.getUsersProxyAgentSettings"	
			}
		} ) )
		.then( function( res ){
			return res
		} )	
	};
	
	$scope.saveSettings = function() {
		return $scope.doSaveAgentSettings( 
			app.crackMask( $scope.settings.DMask ).mask, 
			app.crackMask( $scope.settings.HMask ).mask, 
			app.crackMask( $scope.settings.MMask ).mask )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", "Data successfully saved.", "message");
				return null;
			} else {
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");	
		} )
	};
	
	$scope.doSaveAgentSettings = function( d, h, m ) {
		var isEnabled = ( $scope.settings.agentEnabled )?1:0;
		return Promise.resolve( $.ajax( {
			type: "POST",				
			url: $scope.gv.urlPrefix,
			data: {
				"func"		:	"sscommon.saveAgentSchedule",
				'agentID'	:	9028,
				'userID'	:	1000,
				'agentName'	:	'KpoJOCUsersProxyAgent',
				'dayMask'	:	d,
				'hourMask'	:	h,
				'minuteMask':	m,
				'enabled'	:	isEnabled
			}
		} ) )
		.then( function( res ) {
			return res;
		} )
	};
	
	$scope.init = function() {
		$scope.modalScope.loading( "Waiting...");
		return $scope.getSettings()
		.then( function( settings ) {
			if( settings.ok  ){
				var data = settings.data;
				settings = settings.settings;
				$scope.settings = {
					agentEnabled:( data.ScheduleEnabled ) ? true : false, 
					// Next three rows need in the describe.
					// Schedule agent data   do't save if no recive all masks. 
					// In this case, default values will be stored.
					// Similarly happens, when reading settings.
					DMask : ( settings && settings.DMask ) ? app.makeMask( 7, settings.DMask ) : app.makeMask( 7, 0 ),
					HMask : ( settings && settings.HMask ) ? app.makeMask( 24, settings.HMask ) : app.makeMask( 24, 0 ),
					MMask : ( settings && settings.MMask ) ? app.makeMask( 12, settings.MMask ) : app.makeMask( 12, 0 )
				}
				$scope.modalScope.close();
				setTimeout( function() { $scope.$apply(); } );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Message", err.message, "error");	
		} ) 
	}
	
	$timeout( function () {
		$scope.init()
	} );
} );
