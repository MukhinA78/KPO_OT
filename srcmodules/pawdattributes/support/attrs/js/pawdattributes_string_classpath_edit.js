var classListCtrl = function ($scope, $http, $q, $window) {
	angular.element(document).ready( function () {
		$scope.availableClassSettings = commonData.availableClassSettings;
		$scope.existsClassifications = commonData.existsClassifications;
		$scope.addClass = function(){
			$scope.availableClassSettings.push( { "value" : null } );
			setTimeout(function(){ $scope.$apply(); });
		};
		
		$scope.deleteClass = function( key ) {
			var row = _.find( $scope.availableClassSettings, { "$$hashKey":key } );
			if( row ) {
				_.remove( $scope.availableClassSettings, { "$$hashKey": key } );
				$scope.updateAvailableClass();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.updateAvailableClass = function() {
			var savedData = [];
			var newData = $.extend(true, [], $scope.availableClassSettings );
			_.forEach( newData, function( data ) {
				if( data ) {
					if( data['value'] ) {
						savedData.push( data.value )
						savedData = _.uniq(savedData, function (e) {
						  return e;
						});
					}
				}
			});
			$("#settingsForClassAllow").val( JSON.stringify( savedData ) );
		};
		setTimeout(function(){ 
			$scope.updateAvailableClass();
			$scope.$apply(); 
		});
	});
};