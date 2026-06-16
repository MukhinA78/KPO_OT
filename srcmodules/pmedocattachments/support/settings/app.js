var MsgConfirm = function(message, hideb, calback) {
	ssFunc__ShowModalPopUp(500, 'popup_name', messagesObj.warning, message, hideb, calback);
};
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
			scope.style = function() {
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

app.controller('settingsCtrl', function($scope, $timeout ) {
	$scope.existsClassifications = gv_vars.existsClassifications;
	$scope.classifications=[];
	$timeout( function(){
		if( settings.classifications.length > 0 ) {
			var i;
			for( i = settings.classifications.length - 1; i>=0; i-- ) {
				$scope.classifications.push( {"ID": settings.classifications[i] } );
			};
		}
		$scope.$apply();
	});
	
	$scope[valueFolderModel] = settings.attachmentsFolderID;
	$scope.updateRights = settings.updateRights;
	
	$scope.addClassification = function() {
		$scope.classifications.push({
			
		});
	};
	
	$scope.delClassification = function( key ) {
		var row = _.remove( $scope.classifications, { "$$hashKey":key } );
		setTimeout( function(){ 
			$scope.$apply();
		} );
	};
	
	$scope.saveSettings = function(){
		$scope.modalScope.loading( "Waiting..." );
		
		var setting;
		var i, _class = []
		for( i = $scope.classifications.length - 1; i>=0; i-- ) {
			_class.push( $scope.classifications[i].ID )
		}; 
		Promise.resolve( jQ.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"		:	"pmeattachmentsadmin.saveSettings",
				'attachmentFolder'	:	jQ("#aFolder__ID").val(),
				'updateRights'		:	$scope.updateRights,
				'classifications'	:	JSON.stringify( _class )
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				$scope.modalScope.alert("", "Data successfuly saved", "message");
			} else {
				throw new Error( res.errMsg );
			}
		})
		.caught( function( err ) {
			$scope.modalScope.alert("Error", messagesObj.error + ':' + err.message, "error");
		})
		.finally( function(){
			
		});
	}
	
	$timeout( function(){ 
		$scope.$apply();
	} );
});