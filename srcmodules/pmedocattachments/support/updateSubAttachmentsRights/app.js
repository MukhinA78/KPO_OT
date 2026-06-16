var app = angular.module('myApp', ['MavAngularDirectives']);
app.controller('updateRightsCtrl', function($scope, $timeout ) {
	$scope.modalScope = null;
	$scope.initData = initData;
	$scope.countAttachments = ( $scope.initData.ok )?$scope.initData.countAttachments:0;
	$scope.ready = 0;
	$scope.error = $scope.initData.errMsg;
	$scope.isError = false;
	$scope.showLogUpdateRightsAgent = function() {
		window.location.href = urlPrefix + "?func=pmeattachmentsadmin.updateRightsLog"
	};
	$scope.updateCacheRow = function( row ) {
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pmeattachmentsadmin.updateAttachSubFolderRightsPartial",
				"row"	:	"{" + row.join( "," ) + "}"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return res.countUpdated
			} else {
				return 0
			}
		} )
	};
	$scope.updateRightsAgent = function() {
		$scope.isError = false;
		$scope.modalScope.loading( "Waiting...");
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pmeattachmentsadmin.startDistributedAgentUpdateRights"
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "result", "Success !!!", "message" );
			} else {
				throw new Error( res.errMsg )
			}
		} )
		.caught( function( err ) {
			$scope.isError = true
			setTimeout( function(){ 
				$scope.modalScope.alert( "Error", err.message, "error" );
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function(){ $scope.$apply(); } );
		})
	};
	$scope.updateRights = function( data, ready ) {
		if( !ready ) {
			$scope.ready = 0;
		} else {
			$scope.ready = ready;
		}
		if( !data ) {
			data = $scope.initData.dataForUpdate;
		};
		setTimeout( function() {  
			var isError = false;
			$scope.modalScope.loading( "Waiting...");
			if( data.length > 0 ){
				var mapData = ( data.length > 1 ) ? [data[0], data[1]]:[data[0]];
				return Promise.map( mapData, function( item ) {
					return $scope.updateCacheRow( item )
					.then( function( res ){
						$scope.ready += res;
						setTimeout( function(){ $scope.$apply(); } );
						return res
					} )
				} )
				.then( function( results ){	
					_.pullAt( data, 0, results.length - 1 );
					if( data.length > 0  ) {
						$scope.updateRights( data, $scope.ready );
					} else {
						setTimeout( function() { 
							$scope.modalScope.alert( "result", "Success !!!", "message" );
						}, 200 );
					}
				} )
				.caught( function( err ) {
					isError = true
					setTimeout( function(){ 
						$scope.modalScope.alert( "Error", err.message, "error" );
					}, 200 );
				} )
				.finally( function() {
					if( !isError ){
						$scope.modalScope.close();
					}
					setTimeout( function(){ $scope.$apply(); } );
				})
			} else {
				$scope.modalScope.alert( "result", "Ok !!!", "message" );
			}
		} );
	};
});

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
					'width': (newValue.w - 25)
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
});