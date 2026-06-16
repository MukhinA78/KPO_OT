var app = angular.module('bulkApp', ['MavAngularDirectives'] );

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
	var urlpart
	var scopeBody = {
		searchedData : gvars.searchedData,
		targetCompound: gvars.targetCompound,
		processDisabled: false,
		everythingUploaded: false,
		
		browseFolder : function( foldername, selectableType ) {
			var windowWidth = 800,
				windowHeight = 600,
				dualScreenLeft = window.screenLeft != undefined ? window.screenLeft : screen.left,
				dualScreenTop = window.screenTop != undefined ? window.screenTop : screen.top,
				screenwidth = window.innerWidth ? window.innerWidth : document.documentElement.clientWidth ? document.documentElement.clientWidth : screen.width,
				screenheight = window.innerHeight ? window.innerHeight : document.documentElement.clientHeight ? document.documentElement.clientHeight : screen.height,
				leftpos = ( ( screenwidth / 2 ) - ( windowWidth / 2 ) ) + dualScreenLeft,
				toppos = ( ( screenheight / 2 ) - ( windowHeight / 2 ) ) + dualScreenTop;
			var host = document.location.host;
				
				if (host == "tstapp24.kio.kz") {
					urlpart = "?func=ll&objId=4933772&objAction=targetBrowse"
				} else if (host == "ecm2.kio.kz") {
					urlpart = "?func=ll&objId=29513378&objAction=targetBrowse"
				} else {
					urlpart = "?func=ll&objAction=targetBrowse"
				}
				
			$scope.wPopUpWindow = window.open(gvars.urlPrefix + urlpart +
					"&headerLabel=" + gvars.SelectFolder +
					"&formname=invForm" + 
					"&fieldprefix=" + foldername + 
					"&selectScreen={" + selectableType + "}" , //node subtypes, folders only
					"SelectWidget",
					'height=' + windowHeight + ',width=' + windowWidth + ',left=' + leftpos + ', top=' + toppos + ', resizable=yes, scrollbars=yes, menubar=no');
			if ( !$scope.eventInterval ) {
				$scope.eventInterval = window.setInterval( function() {
					try {
						if ( $scope.wPopUpWindow == null || $scope.wPopUpWindow.closed ) {
							window.clearInterval( $scope.eventInterval );
							$scope.targetCompound.ID = (invForm[ foldername + '_ID' ])?invForm[ foldername + '_ID' ].value:null;
							$scope.targetCompound.Name = (invForm[ foldername + '_Path' ])?invForm[ foldername + '_Path' ].value:null;
							$scope.eventInterval = null;
							$scope.wPopUpWindow = null;
						}
					} catch (e) {
					}
				}, 300);
			}
			if ( $scope.wPopUpWindow.focus ) {
				$scope.wPopUpWindow.focus();
			}
		},
		
		uploadTo : function( formData ) {
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gvars.urlPrefix,
				processData: false,
				contentType: false,
				data: formData
			}) )
			.then( function( res ){
				var newRes = {};
				if ( typeof res == 'string' && res.indexOf('html') > - 1 ) {
					newRes.ok = false;
					newRes.errMsg = "Error dispatching request";
					return newRes
				}
				
				return res
			} )
		},
		
		uploadOne: function( key ) {
			
			var row =_.find( $scope.searchedData, { "$$hashKey" : key } );
			if( !row ) {
				return Promise.resolve( null );
			}
			var nodeID = row.id;
			var formData = new FormData();
			formData.set( "func", "warehousedocs.AddMrrFromWarehouseProcess" );
			formData.set( "parentID", $scope.targetCompound.ID );
			formData.set( "nodeID", nodeID );
			
			return $scope.uploadTo( formData )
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
				
		uploadAll : function( iter ) {
			if ($scope.targetCompound.ID == 0) {
				
				$scope.modalScope.alert("Warning", "*** Please, select target compound node ***", "warning")
				return true;
			}
			if( iter < $scope.searchedData.length ) {
				$scope.modalScope.loading( "Please, wait.");
				var row = $scope.searchedData[ iter ];
				var key = row[ "$$hashKey" ];
				return $scope.uploadOne( key )
				.then( function( res ){
					//row.uploaded = true;
					return $scope.uploadAll( iter + 1 )
				} )
			} else {
				$scope.everythingUploaded = true;
				$timeout( function(){
					//$scope.modalScope.alert( "Message", "Uploading has been completed.", "message" );
					$scope.modalScope.close();
					$scope.$apply();
				}, 200 );
				return true;
			}
		},
		closeWindow : function(){
			window.close()
		},
		goto : function(nodeID){
			location.href='/otcs/cs.exe?func=ll&objId=' + nodeID + '&objAction=browse'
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