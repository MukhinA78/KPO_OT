var app = angular.module('myApp', ['MavAngularDirectives']);
 
app.controller('restoreCtrl', function($scope, $http, $q ) {
	$scope.doRestoreAttachments = function( objID ) {
		$scope.modalScope.loading( "Please, wait." );
		Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pmeattachments.doRestoreAttachments",
				'objID'		:	objID.toString()
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert( "Message", messagesObj.AllAttachmentsAreSuccessfullyRestored, "message")
				.then( function(){
					window.location.href = nextUrl;
				} )
			} else {
				throw new Error( ( res.errMsg ) ? res.errMsg : messagesObj.AllAttachmentsCouldNotBeRestored );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert( "Error", err.message, "error" );
		})
		.finally( function(){
			setTimeout(function(){ $scope.$apply(); });
		});	
	}
});