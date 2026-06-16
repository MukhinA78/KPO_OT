var app = angular.module('ugExpApp', ['MavAngularDirectives', 'Directives']);

app.controller( 'mainCtrl', function( $scope, $timeout ) {
	
	var scopeBody = {
		gv : gvars,
		tr : gvars.tr,
		uploadFile : function() {
			$scope.result = [];
			return $scope.uploadExpScope.show( "Upload export file" )
			.then( function( res ){
				if( res.ok ){
					$scope.result = res.data;
					$scope.modalScope.close();
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				setTimeout( function(){
					$scope.modalScope.close();
					$scope.modalScope.alert( "Message", err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				setTimeout( function(){
					$scope.$apply();
				}, 200 );
			} )
		},
		init : function() {
			
		}
	};
	
	$timeout(function() {
		$scope = $.extend( $scope, scopeBody);
		$scope.init();
	});
} );