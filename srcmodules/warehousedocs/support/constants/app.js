var app = angular.module( 'constantsApp', ['MavAngularDirectives'] );
app.directive( 'maincontent', function ( $window ) {
	return function( scope, element ) {
		var w = angular.element($window);
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch( scope.getWindowDimensions, function ( newValue, oldValue ) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {	  
				 return {
					'width': ( newValue.w - 25 ),
					'height': ( newValue.h - 270 ),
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

app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	$scope.modalScope = null;
	$scope.wPopUpWindow = null;
	$scope.eventInterval = null;
	$scope.existsCategories = existsCategories;
	$scope.settings = settings;
	$scope.saveSettings = function(){
		
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"warhouseadmin.saveConstantsSettings",
				"data"	:	JSON.stringify( $scope.settings )
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "", "ok.", "message");
			} else {
				if( res.errMsg ) {
					throw new Error( res.errMsg );
				}
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
	};
	
	$scope.groupSelect = function( prefix, title ) {
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( urlPrefix + "?func=user.SelectUserDlg&DisplayUserName&title=" + title + 
					"&NoUsers=TRUE" + 
					"&formname=constants" + 
					"&fieldprefix=" + prefix, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							var	val		=	$("#" + prefix + "_ID").val(),
								name	=	$("#" + prefix + "_Name").val();
							if( !$scope.settings ) {
								$scope.settings = {};
							};
							if( val && name ) {
								$scope.settings[prefix+'ID'] = parseInt(val, 10);
								$scope.settings[prefix+'Name'] = name;
								$("#" + prefix + "_ID").val( null );
								$("#" + prefix + "_Name").val( null );
								$("#" + prefix + "_SavedName").val( null );
								$scope.dataChange = true;
								setTimeout( function(){ $scope.$apply(); } );
							};
							setTimeout(function(){ $scope.$apply(); });
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						};
					} catch ( e ) {
						$scope.modalScope.alert( "error", e.message, "error" );
					}
					wPopUpWindow = null;
				}, 300 );
			}
		} else {
			$scope.modalScope.alert( "error", "Window already open.", "message")
		}
	};
	$scope.init = function() {
		
	};
	$timeout(function() {
		$scope.init();
	});
} )
