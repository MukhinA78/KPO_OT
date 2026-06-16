var app = angular.module('myApp', ['MavAngularDirectives']);
app.controller('parametersCtrl', function($scope, $http, $q ) {
	
	var scopeBody = {
		data:gv.data,
		init: function() {
			setTimeout( function() { $scope.$apply(); } );
		},
		addNewRow: function() {
			$scope.data.push({});
		},
		deleteRow: function( key ) {
			var row;
			if( key ) {
				row = _.find($scope.data, { "$$hashKey": key } );
			}
			if( row ) {
				_.remove($scope.data, { "$$hashKey": key } );
				setTimeout( function() { $scope.$apply(); } );
			}
		},
		save: function() {
			var newObj = $.extend( true, [], $scope.data );
			for( i = 0; i < newObj.length; i++ ){
				if( newObj[ i ][ '$$hashKey' ] ) {
					delete newObj[ i ][ '$$hashKey' ];
				}
			}
			$scope.modalScope.loading( "Please, wait." );
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv.url,
				data: {
					"func"	:	"kpointegration.saveAdditionalReportsSettings",
					"data"	:	JSON.stringify( newObj )
				}
			} ) )
			.then( function( res ){
				if( res.ok ) {
					$scope.modalScope.alert( "Message", "Data successfully saved.", "message");
					return null;
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error");
			} )
			.finally( function() {
				setTimeout( function() { $scope.$apply(); } );
			} )
		}
	}
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} );