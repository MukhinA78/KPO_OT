var strKeyPopUpCtrl = function ($scope, $http, $q, $window) {
	angular.element(document).ready( function () {
		$scope.attrRecordsData = g_vars.attrRecordsData;
		$scope.emptyRecord = [{
			key: null,
			value:null
		}];
		
		$scope.addRow = function(){
			if( $scope.attrRecordsData.length <= 50 ) {
				$scope.attrRecordsData.push( {
					key: null,
					value:null
				} );
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.delRow = function( key ){
			var row = _.find( $scope.attrRecordsData, { "$$hashKey":key } );
			if( row ) {
				var attributeRow = _.remove( $scope.attrRecordsData, { "$$hashKey": key } );
				$scope.saveSettings();
				setTimeout(function(){ $scope.$apply(); });
			}
		};
		
		$scope.recordsChange = function() {
			$scope.saveSettings();
			setTimeout(function(){ $scope.$apply(); });
		};
		
		$scope.saveSettings = function() {
			var newData = $.extend(true, [], $scope.attrRecordsData );
			_.forEach( newData, function( data ) {
				if( data ){
					
					if( data['$$hashKey'] ) {
						delete data['$$hashKey'];
					}
				} 
			} );
			$("#attrRecordsData").val( JSON.stringify( newData ) );
		};
		
		$scope.init = function() {
			setTimeout(function(){ $scope.$apply(); });
		}
		setTimeout(function(){ $scope.init(); });
	});
};