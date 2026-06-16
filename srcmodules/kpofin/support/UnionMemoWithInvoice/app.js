var app = angular.module('unionApp', ['MavAngularDirectives'] );
app.directive('maincontent', function ($window) {
	return function ( scope, element ) {
		var w = angular.element( $window );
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
					'height': ( newValue.h - 320 ),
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

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	$scope.wPopUpWindow = null;
	$scope.selectOtObject = function( pref, subtype, key, description ) {
		if( key ){
			pref+=key;
		}
		
		if( !$scope.wPopUpWindow ) {
			var windowWidth = 600,
				windowHeight = 440,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2) ) + dualScreenTop;
			
			$scope.wPopUpWindow = window.open( gvars.url + "?func=ll&objAction=targetBrowse&headerLabel=" + description + 
					"&selectScreen=%7B"+subtype+"%7D" + 
					"&formname=UnionForm" + 
					"&fieldprefix=" + pref, 
					'', 
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow  == null || $scope.wPopUpWindow.closed ) {
							
							$scope[pref+'ID'] = (UnionForm[ pref + '_ID' ])?UnionForm[ pref + '_ID' ].value:null;
							$scope[pref+'Name'] = (UnionForm[ pref + '_Path' ])?UnionForm[ pref + '_Path' ].value:null;
							window.clearInterval( $scope.eventInterval );
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
							setTimeout( function() { $scope.$apply(); } );
						}
					}
					catch (e) {
					}
				}, 300);
			}
		} else {
			$scope.modalScope.alert( "Error", "Window already open.", "error");
		}
	};
	
	$scope.toUnion = function() {
		if( !$scope.destinationID ){
			$scope.modalScope.alert( "Message", "Please select target for union.", "error");
			return
		}
		$scope.modalScope.loading( "Please, wait." );
		$("#toUnion").prop( "disabled", true );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: gvars.url,
			data: {
				"func"			:	"kpofin.unionMemoWithInvoice",
				"srcNodeID"		:	gvars.srcNodeID,
				"destinationID"	:	parseInt( $scope.destinationID )
			}
		} ) )
		.then( function( res ){
			$scope.modalScope.close();
			$("#message").html(res.message);
			$("#result").show();
			if (res.ok == true){
				gvars.nextUrl = res.newDest;
			}
			return null;
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	
	$scope.init = function() {
		
	};
	
	$scope.back = function(){
		window.location.href = gvars.nextUrl;
	};
	
	$timeout(function() {
		$scope.init();
	});
} );