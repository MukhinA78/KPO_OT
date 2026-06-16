var app = angular.module('App', []);
app.controller('mainCtrl', function($scope, $http, $q ) {
	$scope.existsClassifications = existsClassifications;
	$scope.settings = {
		permitedclassification:( permDocNumberingSettings && parseInt( permDocNumberingSettings.permitedclassification, 10 ) )?parseInt( permDocNumberingSettings.permitedclassification, 10 ):null,
		deniedclassification:( permDocNumberingSettings && parseInt( permDocNumberingSettings.deniedclassification, 10 ) )?parseInt( permDocNumberingSettings.deniedclassification, 10 ):null
	};
	$scope.saveSettings = function() {
		$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeIn(1);
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdatrributesadmin.savePermDocNumberingSettings",
				"permitedclassification"	:	( $scope.settings.permitedclassification )?$scope.settings.permitedclassification:undefined,
				"deniedclassification"	:	( $scope.settings.deniedclassification )?$scope.settings.deniedclassification:undefined
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				alert( translates.successfullySaved );
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			alert( err.message );
		} )
		.finally( function() {
			$('#fade_load').css({'filter' : 'alpha(opacity=80)'}).fadeOut(1);
		})
	}
});