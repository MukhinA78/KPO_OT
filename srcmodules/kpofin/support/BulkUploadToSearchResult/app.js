var app = angular.module('bulkApp', ['MavAngularDirectives', 'Upload'] );
console.log("*");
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
					'width': '100%',
					'height': ( newValue.h - 120 ),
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

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	var scopeBody = {
		searchedData : gvars.searchedData,
		processDisabled: true,
		everythingUploaded: false,
		selectFile: function() {
			return $scope.uploadFileDialog.show( "Add file to search result" )
			.then( function( formData ){
				if( formData ) {
					$scope.formData = formData;
					$scope.processDisabled = false;
				}
			} )
			.caught( function( err ) {
				$timeout( function(){ 
					$scope.modalScope.alert( "Message", err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				$timeout( function(){
					$scope.$apply();
				}, 200 );
			} )
		},
		
		uploadFileTo : function( parentID, formData, send ) {
			formData.delete( "parentID" );
			formData.delete( "send" );
			formData.append( "parentID", parentID );
			formData.append( "send", send );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.urlPrefix,
				processData: false,
				contentType: false,
				data: formData
			}) )
			.then( function( res ){
				return res
			} )
		},
		
		uploadOne: function( key, send ) {
			
			var row =_.find( $scope.searchedData, { "$$hashKey" : key } );
			if( !row ) {
				return Promise.resolve( null );
			}
			var parntNodeID = row.id;
			return $scope.uploadFileTo( parntNodeID, $scope.formData, send )
			.then( function( res ){
				if( !res.ok ) {
					throw new Error( res.errMsg );
				}
				row.uploaded = true;
				return res
			} )
			.caught( function( err ) {
				$timeout( function() {
					row.errormessage = err.message;
				}, 200 );
			} )
			.finally( function() {
				$timeout( function(){
					$scope.$apply();
				}, 200 );
			} )
		},
		
		uploadAllAndSendToArchive : function( iter ) {
			if( iter < $scope.searchedData.length ) {
				$scope.modalScope.loading( "Please, wait.");
				var row = $scope.searchedData[ iter ];
				var key = row[ "$$hashKey" ];
				return $scope.uploadOne( key, true )
				.then( function( res ){
					
					return $scope.uploadAllAndSendToArchive( iter + 1 )
				} )
			} else {
				$scope.everythingUploaded = true;
				$timeout( function(){
					$scope.modalScope.alert( "Message", "Uploading has been completed.", "message" );
					$scope.$apply();
				}, 200 );
				return true;
			}
		},
		
		uploadAll : function( iter ) {
			if( iter < $scope.searchedData.length ) {
				$scope.modalScope.loading( "Please, wait.");
				var row = $scope.searchedData[ iter ];
				var key = row[ "$$hashKey" ];
				return $scope.uploadOne( key, false )
				.then( function( res ){
					
					return $scope.uploadAll( iter + 1 )
				} )
			} else {
				$scope.everythingUploaded = true;
				$timeout( function(){
					$scope.modalScope.alert( "Message", "Uploading has been completed.", "message" );
					$scope.$apply();
				}, 200 );
				return true;
			}
		},
		
		init : function() {
			$('head').append('<meta http-equiv="Cache-Control" content="no-cache, no-store, must-revalidate" />');
			$('head').append('<meta http-equiv="Pragma" content="no-cache" />');
			$('head').append('<meta http-equiv="Expires" content="0" />');
		}
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} );