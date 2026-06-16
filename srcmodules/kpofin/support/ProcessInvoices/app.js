var app = angular.module('invApp', ['MavAngularDirectives', 'Upload'] );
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
		successProcessingEnd: function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( row ) {
				row.hideProcess = true;
				row.disableProcess = true;
				row.errMsg = "Processed.";
				row.errMessage = ""
				row.isProcessed = true;
				row.urlDisabled = false;
				setTimeout( function() {
					$scope.$apply();
				} );
				return;
			}
		},
		errorProcessingEnd: function( key, errMsg ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( row ) {
				row.hideProcess = true;
				if( !row.invDataID || !row.invDataID ) {
					row.disableProcess = true;
				} else {
					row.disableProcess = false;
				}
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
					"func"	:	"kpofin.processInvoices2",
					"regNum":	row.registrationNumber,
					"accountantID":	row.accountantID,
					"hashKey": key
				}
			} ) )
			.then( function( res ){
				var hashKey = res.hashKey;
				if( res.ok ) {
					var resRow =_.find( $scope.invoicesData, { "$$hashKey" : hashKey } );
					if( resRow ) {
						resRow.InvoicesType = res.data.invoiceType;
					}
					$scope.successProcessingEnd( hashKey );
					return Promise.resolve( { "ok" : true } );
				} else {
					//throw new Error( res.errMsg );
					$scope.errorProcessingEnd( hashKey, res.status );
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
		getProcessInvoicesData : function( sID ) {
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv_vars.urlPrefix,
				data: {
					"func"	:	"kpofin.getProcessInvoicesData",
					"sessionID": sID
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
		remove: function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return
			}
			
			return $scope.modalScope.confirm( "Message", "Are you sure to remove '" + row.registrationNumber + "' invoice?", "quest")
			.then( function( ok ){
				if( ok ) {
					$scope.modalScope.loading( "Please, wait." );
					return Promise.resolve( $.ajax({
						type: "POST",
						url: gv_vars.urlPrefix,
						data: {
							"func"	:	"kpofin.removeLocalInvoice",
							"sessionID": gv_vars.sessionID,
							"regNum": row.registrationNumber,
							"invNodeID": ( row.invDataID ) ? row.invDataID : 0,
							"xmlNodeID": ( row.xmlDataID ) ? row.xmlDataID : 0
						}
					}) )
					.then( function( res ){
						if( res.ok ) {
							_.remove( $scope.invoicesData, { "$$hashKey":key } );
							$scope.modalScope.close();
						} else {
							throw new Error( res.errMsg );
						}
					} )
				} else {
					throw new Error( res.errMsg );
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
		addInv : function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return
			}
			return $scope.uploadInvScope.show( "Add Invoice", gv_vars.sessionID, row.registrationNumber)
			.then( function( res ){
				if( res.ok ){
					var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
					if( !row ) {
						return
					}
					row.invDataID = res.data.invDataID;
					row.errMsg = res.data.errMsg;
					row.invUploadDate = res.data.invUploadDate;
					row.addInvDisabled = true;
					if( !row.invDataID || !row.invDataID ) {
						row.disableProcess = true;
						row.hideProcess = true;
						row.errMessage = '';
					} else {
						row.disableProcess = false;
						row.urlDisabled = false;
						row.url = res.data.url;
					}
				} else {
					throw new Error( res.status );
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
		addXml : function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return
			}
			return $scope.uploadXMLDialog.show( "Add XML", gv_vars.sessionID, row.registrationNumber )
			.then( function( res ){
				if( res.ok ){
					var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
					if( !row ) {
						return
					}
					row.xmlDataID = res.data.xmlDataID;
					row.xmlUploadDate = res.data.xmlUploadDate;
					row.addXmlDisabled = true;
					
					row.InvoicesType = ( res.data.InvoicesType ) ? res.data.InvoicesType : 0;
					row.companyName = ( res.data.companyName ) ? res.data.companyName : "";
					
					if( !row.invDataID || !row.invDataID ) {
						row.disableProcess = true;
						row.hideProcess = true;
						row.errMessage = '';
					} else {
						row.disableProcess = false;
					}
				} else {
					$scope.uploadXMLDialog.closeWindow();
					throw new Error( res.status );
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
		update : function( key ){
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return
			}
			//row.invDataID
			return $scope.modalScope.confirm( "Message", "Are you sure, what want to change accountant for '" + row.registrationNumber + "' invoice?", "quest")
			.then( function( ok ){
				if( ok ) {
					$scope.modalScope.loading( "Please, wait.");
					return Promise.resolve( $.ajax({
						type: "POST",
						url: gv_vars.urlPrefix,
						data: {
							"func"	:	"kpofin.invChangeAccountant",
							"invDataID": row.invDataID,
							"accoutantID": row.accountantID
						}
					}) )
					.then( function( res ){
						if( res.ok ) {
							row.accountantChanged = false;
							$scope.modalScope.alert( "Message", "Accountant successfuly changed.", "message");
						} else {
							throw new Error( res.errMsg );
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
				}
			} )
		},
		changeAccountant : function( key ) {
			var row =_.find( $scope.invoicesData, { "$$hashKey" : key } );
			if( !row ) {
				return;
			}
			row.accountantChanged = true;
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
			return Promise.all( [ this.getProcessInvoicesData( gv_vars.sessionID ), this.getInvAccountants( gv_vars.settings.accountantGroupID ) ] )
			.spread( function( invData, accountantsData ){
				var i = 0, el;
				for( i = 0; i < invData.length; i++) {
					el = invData[ i ]
					if( el.invDataID ) {
						el['addInvDisabled'] = true;
					} else {
						el['addInvDisabled'] = false;
					}
					if( el.xmlDataID ) {
						el['addXmlDisabled'] = true;
					} else {
						el['addXmlDisabled'] = false;
					}
					if( !el.invDataID || !el.xmlDataID ) {
						el['disableProcess'] = true;
					} else {
						el['disableProcess'] = false;
					}
					if( el['errMsg'] == 'OK' ) {
						el['disableProcess'] = true;
					}
						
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