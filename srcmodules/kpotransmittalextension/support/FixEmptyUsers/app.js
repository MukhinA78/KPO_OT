var app = angular.module('fixApp', ['MavAngularDirectives']);

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	var scopeBody = {
		fixUsers: () => {
			
			$scope.modalScope.loading( "Wait for the fixes to complete." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gvars.url,
				data: {
					"func"	:	"kpotransext.FixEmptyUsersProcess",
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					
					$scope.modalScope.close();
					$scope.modalScope.alert( "", "Data successfully fixed.", "message");
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				
				$scope.modalScope.close();
				$scope.modalScope.alert( "Error", err.message, "error");
				
			} )
			.finally( function() {
				setTimeout( function(){
					$scope.$apply();
				}, 200 );
			} )
		},
		
		init: () => {
			
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody );
			$scope.init();
		}
	}, 10 );
});