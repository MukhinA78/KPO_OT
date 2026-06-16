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
					'width': '80%',
					'height': ( newValue.h - 250 ),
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
	$scope.gv = gv_vars;
	$scope.errMsg = "";
	$scope.goToPreviewPage = function(){
		window.location.href = $scope.gv.nextUrl;
	}
	$scope.sendToAll = function(){
		$scope.modalScope.loading( "Waiting..." );
		return Promise.resolve( $.ajax({
			type: "POST",
			url	: $scope.gv.urlPrefix,
			data: {
				"func"	:	"kpojoc.sendToAllParticipantsOfWF2",
				'nodeID':$scope.gv.nodeID,
				'WF':$scope.gv.WF
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				
				setTimeout( function(){ 
					$scope.modalScope.alert( "", "All has been successfuly sent." );
				}, 200 );
			} else {
				throw new Error( res.errMsg );
			}
		} )	
		.caught( function( err ) {
			setTimeout( function(){ 
				$scope.modalScope.alert( "Error", err.message );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){
				$scope.$apply();
			}, 200 );
		} )
	}
} )