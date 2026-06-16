var app = angular.module('App', ['MavAngularDirectives'] );
app.controller('mainCtrl', function($scope, $timeout ) {
	$scope.existsClassifications = existsClassifications;
	$scope.settings = {
		permitedclassification:( permDocNumberingSettings && parseInt( permDocNumberingSettings.permitedclassification, 10 ) )?parseInt( permDocNumberingSettings.permitedclassification, 10 ):null,
		deniedclassification:( permDocNumberingSettings && parseInt( permDocNumberingSettings.deniedclassification, 10 ) )?parseInt( permDocNumberingSettings.deniedclassification, 10 ):null
	};
	$scope.saveSettings = function() {
		$scope.isError = false;
		$scope.modalScope.loading( "Waiting...");
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.saveSystemNameAttributeSettings",
				"permitedclassification"	:	( $scope.settings.permitedclassification )?$scope.settings.permitedclassification:undefined,
				"deniedclassification"	:	( $scope.settings.deniedclassification )?$scope.settings.deniedclassification:undefined
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", translates.successfullySaved, "message");
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error");
		} )
		.finally( function() {
		
		})
	}
});