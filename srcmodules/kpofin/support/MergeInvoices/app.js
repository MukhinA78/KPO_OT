var app = angular.module( 'finApp', [ 'MavAngularDirectives' ] );
app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	
	var scopeBody = {
		gv : gvars,
		data : gvars.data,
		
		newTargetBrowseSearch : function( param ) {
			var h = $scope.gv.h;
			var w = $scope.gv.w;
			
			var left = ( screen.width/2 )-( w/2 );
			var top = ( screen.height/2 )-( h/2 );
			
			var options= "height=" + h + ",width=" + w + ",left=" + left + ",top=" + top + ",resizable=yes,menubar=no,scrollbars=yes,toolbar=yes";
			// &kpohr_param - patched param in module KPOHR
			w = window.open( $scope.gv.searchUrl + "&nexturl=" + $scope.gv.nexturl + encodeURIComponent( "&kpohr_param=" + param ), "SimpleSearch", options );
		},
		process: function(  source_compaund, target_compaund ) {
			var formData = new FormData();
			formData.append( "func", "kpofin.MergeInvoicesProcess" );
			formData.append( $scope.data.source_compaund.type + '_compaund_id', source_compaund.value );
			formData.append( $scope.data.target_compaund.type + '_compaund_id', target_compaund.value );
			return Promise.resolve( $.ajax({
				type: "POST",
				url: $scope.gv.url,
				data: formData,
				processData: false,
				contentType: false,
			}) )
			.then( function( res ){
				return res
			} );
		},
		startAssociateNow : function() {
			var source_compaund = document.getElementById( 'compaund_id_' + $scope.data.source_compaund.type );
			var target_compaund = document.getElementById( 'compaund_id_' + $scope.data.target_compaund.type );
			if( source_compaund.value.length <= 2 ) {
				$scope.modalScope.alert( "Error", "Source Invoice is not set", "error" );
				return;
			}
			if( target_compaund.value.length <= 2 ) {
				$scope.modalScope.alert( "Error", "Target Invoice is not set", "error" );
				return;
			}
			if (source_compaund.value == target_compaund.value) {
				$scope.modalScope.alert( "Error", "Source and target employees are equal", "error" );
				return;
			}	
			return $scope.modalScope.confirm( "Confirm merge", "Are you sure you want to merge the profiles? The changes will be irreversible.", "quest" )
			.then( function ( res ) {
				if( res ) {
					$scope.modalScope.loading( "Employees are being merged, please wait..." );
					return $scope.process( source_compaund, target_compaund )
					.then( function( process_res ) {
						if( process_res.ok ) {
							return $scope.modalScope.alert( "", "Invoice successfuly merged", "message" )
							.then( function ( res ) {
								location.reload();
								return true
							} )
						} else {
							throw new Error( process_res.errMsg )
						}
					} );
				}
			})
			.caught( function( err ) {
				$scope.modalScope.alert( "Error", err.message, "error" );
			} )
			.finally( function() {
				
			} );
		},
		init : function() {
			
		}
	}
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope = $.extend( $scope, scopeBody);
			$scope.init();
		}
	}, 10 );
} );