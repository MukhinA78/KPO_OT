var app = angular.module('mailContractApp', ['ngSanitize','MavAngularDirectives']);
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
					 'width': ( newValue.w - 25 ),
					 'height': ( newValue.h - 270 ),
				 };
			};
		}, true);
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function( e ){
			scope.$apply();
		});
	};
});

app.controller( 'mainCtrl', [ "$scope", "$sce", "$timeout", function( $scope, $sce, $timeout ) {
	$scope.modalScope = null;
	$scope.emailTemplateID = null;
	$scope.currentTemplate = "";
	$scope.errorMessage = errorMessage
	$scope.go = sendingReady;
	$scope.objID = objID;
	$scope.infoMessage = translates.waiting;
	$scope.countUpdatesObjects = 0;
	$scope.emailTemplateMessage = emailTemplateMessage;
	$scope.isError = false;
	$scope.disableSend = false;
	$scope.fillTemplate = function() {
		return Promise.resolve( $.ajax( {
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdattributes.fillMailContractTemplate",
				"objID":	$scope.objID,
				"templateID":	( emailTemplateData ) ? emailTemplateData.TemplateID : null,
				"valueAttributeDocuments": "{" +  _( valueAttributeDocuments ).toString() + "}",
				"valueAttributeDistributionGroups": "{" +  _( valueAttributeDistributionGroups ).toString() + "}",
			}
		} ) )
		.then( function( res ){
			return res
		} )
	};
	
	$scope.init = function() {
		if( $scope.go ) {
			$scope.modalScope.loading( "Waiting...");
			$scope.fillTemplate()
			.then( function( res ) {
				if( res.ok ) {
					$scope.emailTemplateMessage = $sce.trustAsHtml( res.message );
				} else {
					throw new Error( res.errMsg );
				}
			} )
			.caught( function( err ) {
				$scope.emailTemplateMessage = "";
				$scope.isError = true;
				$scope.disableSend = true;
				$scope.errorMessage = err.message;
				$scope.modalScope.alert( translates.message, err.message, "error")
				.finally( function(){
					window.location.href = nextUrl;
				} )
			} )
			.finally( function() {
				if( !$scope.isError ) {
					$scope.modalScope.close();
				}
				$scope.isError = false;
				setTimeout( function(){ $scope.$apply(); } );
			} )
		} else {
			$scope.modalScope.alert( translates.message, $scope.errorMessage, "error")
			.finally( function(){
				window.location.href = nextUrl;
			} )
		}
	};
	
	$scope.getObjectsForUpdatePRRights = function() {
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdattributes.getObjectsForUpdatePRRights",
				"objID":	$scope.objID
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				return res
			} else {
				throw new Error( res.errMsg );
			}
		} )
	}
	
	$scope.updatePRRights = function( destanationUsers ) {
		$scope.countUpdatesObjects = 0;
		$scope.infoMessage = translates.waiting + "<br>" + translates.updatePRRightsInProcess;
		setTimeout( function(){ $scope.$apply(); } );
		//return $scope.getObjectsForUpdatePRRights()
		//.then( function( objects ) {
			//return Promise.map( valueAttributeDistributionGroups, function( _objects ) {
				return Promise.resolve( $.ajax({
					type: "POST",
					url: urlPrefix,
					data: {
						"func"				:	"pawdattributes.updateRightsMailContract",
						"objID"				:	$scope.objID,
						"destanationObjects":	"{" +  _( valueAttributeDocuments ).toString() + "}", //"{" + _.pluck( _objects, 'DataID' ).join() + "}",
						"destanationUsers"	:	"{" +  _( destanationUsers ).toString() + "}"//"{" + _.pluck( destanationUsers, 'id' ).join()+ "}" 
					}
				} ) )
				.then( function( res ) {
					//$scope.countUpdatesObjects += _objects.length;
					//var readyProc  = $scope.countUpdatesObjects * 100 / valueAttributeDistributionGroups.length;
					$scope.infoMessage	=	translates.waiting + "<br>" + 
											translates.updatePRRightsInProcess
											// + ", ready " + ( Math.floor( readyProc*10 ) / 10 ) .toString() + "%";
					setTimeout( function(){ $scope.$apply(); } );
					return res
				} )
			//} )
			//.then( function( res ) {
				
				//alert( "YES!!!" );
			//} )	
		//} )
	}
	$scope.sendNotifications = function() {
		$scope.infoMessage = translates.waiting + "<br>" + translates.sendNotificationsInProcess;
		setTimeout( function(){ $scope.$apply(); } );
		$scope.modalScope.loading( "Waiting...");
		
		return Promise.resolve( $.ajax({
			type: "POST",
			url: urlPrefix,
			data: {
				"func"	:	"pawdattributes.sendMailContractNotifications",
				"objID":	$scope.objID,
				"templateID":	( emailTemplateData ) ? emailTemplateData.TemplateID : null,
				"valueAttributeDocuments": "{" +  _( valueAttributeDocuments ).toString() + "}",
				"valueAttributeDistributionGroups": "{" +  _( valueAttributeDistributionGroups ).toString() + "}",
			}
		}) )
		.then( function( res ){
			if( res.ok ) {
				
				return $scope.updatePRRights( /*res.destanationUsers*/valueAttributeDistributionGroups )
				.then( function( res1 ){
					setTimeout( function(){
						$scope.modalScope.alert( translates.message, translates.NotificationsAreSuccessfullySent, "message")
						.finally( function(){
							window.location.href = nextUrl;
						} )
					}, 300 );
				} )
			} else {
				throw new Error( res.errMsg );
			}
		} )
		.caught( function( err ) {
			setTimeout( function() { 
				$scope.modalScope.alert( translates.message, err.message, "error")
				.finally( function(){
					window.location.href = nextUrl;
				} )
			}, 200 );
		} )
		.finally( function() {
			setTimeout( function() {
				$scope.$apply(); 
			}, 200 );
		} )
	};
	
	$scope.cancel = function() {
		window.location.href = nextUrl;
	};
	
	//$timeout(function() {
	//	$scope.init();
	//});
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} ] )
