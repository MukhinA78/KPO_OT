var app = angular.module('invApp', ['MavAngularDirectives'] );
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

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	
	var scopeBody = {
		invoicesData: [],
		invAccountants: [],
		existsInvoiceTypes : gv_vars.existsInvoiceTypes,
		back : function() {
			window.location.href = gv_vars.nextUrl;
		},
		successProcessingEnd: function( row ) {
			if( row ) {
				row.hideProcess = true;
				row.disableProcess = true;
				row.status = "Processed";
				row.errMessage = ""
				row.isProcessed = true;
				setTimeout( function() {
					$scope.$apply();
				} );
				return;
			}
		},
		errorProcessingEnd: function( row, errMsg ) {
			if( row ) {
				row.hideProcess = true;
				row.errMessage = errMsg;
				setTimeout( function(){ 
					$scope.$apply();
				} );
				return;
			}
		},
		
		submitInv : function( i ) {
			if( $scope.invoicesData.length > i ) {
				return $scope.process( $scope.invoicesData[ i ].$$hashKey )
				.then( function( res ) {
					i = i + 1
					return $scope.submitInv( i )
				} )
				.caught( function( err ) {
					throw new Error( err.message );
				} )
				.finally( function() {
					setTimeout( function(){
						$scope.$apply();
					}, 200 );
				} )
			} else {
				return Promise.resolve( { "ok" : true } );
			}
		},
		submitInvoices : function() {
			
			$scope.modalScope.loading( "Please, wait." );
			return $scope.submitInv( 0 )
			.then( function( res ) {
				return Promise.resolve( res );
			} )
			.then( function( res ){
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				setTimeout( function(){
					$scope.modalScope.alert( "Message", err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				setTimeout( function(){
					$scope.$apply();
				}, 200 );
			} )
		},
		process : function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				$scope.errorProcessingEnd( key, "Row was't finded." );
				return Promise.resolve( { "ok":false } );
			}
			if( !row.accountantID ) {
				row.hideProcess = true;
				$scope.errorProcessingEnd( key, "Accountant field was't filed." );
				return Promise.resolve( { "ok" : false } );
			}
			if( !row.invDataID || !row.invDataID ) {
				row.hideProcess = true;
				$scope.errorProcessingEnd( key, "Invoice or Xml file wasn't find." );
				return Promise.resolve( { "ok" : false } );
			}
			row.hideProcess = false;
			if( row.disableProcess ) {
				row.hideProcess = true;
				return Promise.resolve( { "ok" : false } );
			}
			row.disableProcess = true;
			
			setTimeout( function(){
				$scope.$apply();
			});
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv_vars.urlPrefix,
				data: {
					"func"	:	"kpofin.processInvoices3",
					"invDataID":	row.invDataID,
					"accountantID":	row.accountantID
				}
			} ) )
			.then( function( res ){
				var resRow =_.find( $scope.invoicesData, { "invDataID" :  res.invDataID } );
				if( res.ok ) {
					if( resRow ) {
						$scope.successProcessingEnd( resRow );
					}
					return Promise.resolve( { "ok" : true } );
				} else {
					//throw new Error( res.errMsg );
					if( resRow ) {
						$scope.errorProcessingEnd( resRow, res.errMsg );
					}
					return Promise.resolve( setTimeout( function(){
						return { "ok" : false }
					}, 1000 ) );
				}
			} )
			.caught( function( err ) {
				setTimeout( function(){
					$scope.modalScope.alert( "Message", err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				setTimeout( function(){ 
					$scope.$apply();
				}, 200 );
			} )
		},
		getProcessBTPInvoicesData : function( location ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv_vars.urlPrefix,
				data: {
					"func"	:	"kpofin.getProcessBTPInvoicesData",
					"location": location
				}
			}) )
			.then( function( res ){
				if( res.ok ) {
					return res.data
				} else {
					throw new Error( res.errMsg );
				}
			} )
		},
		
		getInvAccountants : function( gID ) {
			if( gID ){
				return Promise.resolve( $.ajax({
					type: "POST",
					url: gv_vars.urlPrefix,
					data: {
						"func"	:	"kpofin.getUsersOfGroup",
						"groupID": gID
					}
				}) )
				.then( function( res ){
					if( res.ok ) {
						return res.data
					} else {
						throw new Error( res.errMsg );
					}
				} )
			} else {
				return Promise.resolve( [] );
			}
		},	
		changeAccountant : function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return;
			}
			row.accountantChanged = true;
			row.disableProcess = false;
		},
		checkUpdateDisabled : function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return true;
			}
			if( row.isProcessed && row.accountantChanged && row.invDataID ){
				return false;
			} else {
				return true;
			}
		},
		init : function() {
			$scope.modalScope.loading( "Please, wait.");
			return Promise.all( [ this.getProcessBTPInvoicesData( gv_vars.location ), this.getInvAccountants( gv_vars.settings.accountantGroupID ) ] )
			.spread( function( invData, accountantsData ){
				var i = 0, el;
				for( i = 0; i < invData.length; i++) {
					el = invData[ i ]						
					el['updateDisabled'] = true;
					el['accountantChanged'] = false;
				}
				$scope.invoicesData = invData;
				$scope.invAccountants = accountantsData;
				$scope.modalScope.close();
			} )
			.caught( function( err ) {
				setTimeout( function(){ 
					$scope.modalScope.alert( "Message", err.message, "error");
				}, 200 );
			} )
			.finally( function() {
				setTimeout( function(){
					$scope.$apply();
				}, 200 );
			} )
		}
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody );
			$scope.init();
		}
	}, 10 );
} );