var app = angular.module('App', ['MavAngularDirectives'] );
app.directive('maincontent', function ($window) {
	return function ( scope, element ) {
		var w = angular.element($window);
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
					'height': ( newValue.h - 270 ),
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
app.directive('imageonload', function() {
	return {
		restrict: 'A',
		link: function(scope, element, attrs) {
			element.bind( 'load', function() {
				scope.calcImage();
				scope.$apply(attrs.imageonload);
			});
		}
	};
});
app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	
	$scope.stamps = ["Reviewed", "Approved", "Agreed with", "Ok", "Reject"];
	$scope.stamp = "Reviewed";
	$scope.position = 4;
	$scope.statuses = g_vars.statuses;
	$scope.calcImage = function () {
		var img = $("#img-thumbnail");
		if( $(img).prop( 'naturalWidth' ) > $(img).prop( 'naturalHeight' ) ) {
			$("#container").removeClass( "vertical" ).addClass( "horisontal" );
		}
		return null;
	};
	
	$scope.setPosition = function(position){
		$scope.position = position;
		$(".stamp").removeClass("stamp-selected");
		$("#stamp_" + position).addClass("stamp-selected");
		return null;
	};
	
	$scope.setPositionI = function(){
		return $scope.setPosition($scope.position);
	};
	
	$scope.setStamp = function() {
		
		$scope.modalScope.loading( "Please, wait." );
		$("#setStamp").prop( "disabled", true );
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: g_vars.urlPrefix,
			data: {
				"func"	:	"kpofin.setStampToDocument",
				"nodeID":	g_vars.nodeID,
				"position":	$scope.position,
				"statusID":	$scope.status
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				if( $scope.status > 0 ) {
					$scope.curversionNum = res.versionNum;
					return $scope.setAttrs()
					.then( function( res ) {
						$scope.modalScope.close();
						//$("#result").css( "background-color", "lightgreen" );
						$("#message").html( res.message );
						$("#result").show();
						//$scope.modalScope.alert( "", "Stamp successfuly added.", "message");
						return null;
					} )
				} else {
					$scope.modalScope.close();
					//$scope.modalScope.alert( "", "Stamp successfuly added.", "message");
					$("#message").html( res.message );
					$("#result").show();
					return null;
				}
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			//$scope.modalScope.alert( "Error", err.message, "error");
			$scope.modalScope.close();
			$("#message").html( err.message );
			$("#result").show();
		} )
		.finally( function() {
			setTimeout( function() { $scope.$apply(); } );
		} )
	};
	
	$scope.setAttrs = function() {
		return $scope.getVersion()
		.then( function( ver ){
			if( ver <= $scope.curversionNum ) {
				return $scope.setAttrs()
			} else {
				return Promise.resolve( $.ajax( {
					type: "POST",
					url: g_vars.urlPrefix,
					data: {
						"func"		:	"kpofin.setAttrsAfterStamp",
						"nodeID"	:	g_vars.nodeID,
						"position"	:	$scope.position,
						"statusID"	:	$scope.status
					}
				} ) )
				.then( function( res ){
					$scope.modalScope.close();
					return res;
				} )
				.finally( function() {
					setTimeout( function() { $scope.$apply(); } );
				} )
			}
		} )
	};
	
	$scope.getVersion = function() {
		
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: g_vars.urlPrefix,
			data: {
				"func"	:	"kpofin.getVersionNum",
				"nodeID":	g_vars.nodeID
			}
		} ) )
		.then( function( res ){
			if( res.ok ) {
				
				return ( res.versionNum ) ? parseInt( res.versionNum ) : 0;
			} else {
				throw new Error( res.errMsg )
			}
		} )
	};
	
	$scope.back = function() {
		window.location.href = g_vars.nextUrl;
	};
} );