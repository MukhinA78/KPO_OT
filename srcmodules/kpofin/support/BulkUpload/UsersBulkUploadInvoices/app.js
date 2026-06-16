var app = angular.module('bulkApp', ['MavAngularDirectives'] );
app.directive('maincontent', function ( $window ) {
	return function ( scope, element ) {
		var w = angular.element( $window );
		scope.getWindowDimensions = function () {
			return {
				'h': w.height(),
				'w': w.width()
			};
		};
		scope.$watch( scope.getWindowDimensions, function ( newValue, oldValue ) {
			scope.windowHeight = newValue.h;
			scope.windowWidth = newValue.w;
			scope.style = function () {
				return {
					'width': '100%',
					'height': ( newValue.h - 320 )
				};
			};
		}, true );
		w.bind('resize', function () {
			scope.$apply();
		});
		
		w.bind("load", function(e){
			scope.$apply();
		});
	};
});

app.controller( 'mainCtrl', function( $scope, $timeout, $controller ) {
	$scope.invAccountants = [ { id:'0', name:'empty' } ];
	$scope.sessionID = crypto.randomUUID();
	$scope.previewInvoiceNode = document.querySelector("#invoice_template");
	$scope.previewInvoiceNode.id = "";
	$scope.previewInvoiceTemplate = $scope.previewInvoiceNode.parentNode.innerHTML;
	//
	$scope.uploadedInvoices = 0;
	$scope.allInvoices = 0;
	$scope.disabledUploadAll = true;
	$scope.disabledNext = true;
	$scope.getSessionID = function() {
		return $scope.sessionID;
	};
	$scope.reload = function() {
		location.reload();
	};
	$scope.invoiceDropzone = new Dropzone("#uploadInvoicesForm", { // Make the whole body a dropzone
		url: gv_vars.urlPrefix,
		parallelUploads: 20,
		createImageThumbnails: false,
		previewTemplate: $scope.previewInvoiceTemplate,
		//acceptedFiles: ".pdf",
		parallelUploads: 1,
		maxFiles: 200,
		autoProcessQueue: false,
		clickable: "#uploadInvoicesForm",
		previewsContainer: "#invoices_preview", // Define the container to display the previews
		params: {	"func" : "kpofin.uploadUrgentInvoices", 
					"sessionID" : $scope.getSessionID(), 
					"departmentNodeID" : gv_vars.departmentNodeID },
		init: function() {
			this.on("sending", function( file, xhr, formData ) {
				var e = $( file.previewElement ).find('.DocType');
				if( e.val() ) {
					$scope.DocType = encodeURIComponent( e.val() );
					formData.append("DocType", $scope.DocType );
				}
				e = $( file.previewElement ).find('.CatType');
				if( e.val() ) {
					$scope.CatType = encodeURIComponent( e.val() );
					formData.append("CatType", $scope.CatType );
				}
				e = $( file.previewElement ).find('.IsInvoice');
				if( e.val() ) {
					formData.append("IsInvoice", encodeURIComponent( e.val() ) );
				}
				if( gv_vars.departmentName ) {
					formData.append("departmentName", encodeURIComponent( gv_vars.departmentName ) );
				}
				formData.append("invoiceName", $("#invoiceName").val() );
			});
			
			this.on('success', function( file, res ){
				
				var ct = file.xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
					$scope.modalScope.loading( "Error dispatching request. You maybe need to log in...");
				}
				if ( ct.indexOf('json') > -1 ) {
					if( res.ok ) {
						if( res.isInvoice ){
							$scope.invoiceNodeID = res.node.id;
						}
						
						$( file.previewElement ).find( ".dz-ok" ).css( 'display', 'block' );
						$( file.previewElement ).find( ".button.cancel" ).css( 'display', 'none' );
						var _name = $( file.previewElement ).find( ".name" ).html();
						$( file.previewElement ).find( ".name" ).html( "<a href=" + res.node.url + " target='_blank' style='cursor:pointer;'>" + _name +"</a>" );
						$scope.uploadedInvoices += 1;
					} else {
						$(file.previewElement).addClass("dz-error").find('.error-message').text(res.status);
					}
				}
			});
		},
		accept: function(file, done) {
			$scope.allInvoices += 1;
			done();
			setTimeout( function(){	$scope.$apply(); } );
			
		}
	});
	
	$scope.back = function(){
		window.location.href = gv_vars.nextUrl;
	};
	$scope.radioChangeAdded = 0;
	$scope.init = function() {
		
		$scope.previewInvoiceNode.parentNode.removeChild($scope.previewInvoiceNode);
		$scope.invoiceDropzone.on("processing", function() {
			this.options.autoProcessQueue = true;
		});
		
		$scope.invoiceDropzone.on("queuecomplete", function() {
			this.options.autoProcessQueue = false;
		});
		
		$scope.changeDocType = function( e, el ) {
			if( !el ) {
				return
			}
			
			var table = el.parentNode.parentNode.parentNode.parentNode;
			var row = el.parentNode.parentNode.parentNode;
			var val = $(el).val();
			$scope.selectedDocType = val;
			
			var t, docTypes = $( table ).find( "select[class='DocType']");
			for( t of docTypes ) {
				$( t ).val( val );
			}
			
			if( val == "" ){
				var t, catTypes = $( table ).find( "select[class='CatType']");
				for( t of catTypes ) {
					$( t ).html( "" );
				}
				return;
			}
			$scope.modalScope.loading( "Please, wait.");
			return Promise.resolve( $.ajax({
				type: "POST",
				url: gv_vars.urlPrefix,
				data: {
					"func"	:	"kpofin.getCatOfMemoByDocType",
					"docType":	val
				},
			}) )
			.then( function( res ){
				if( !res.ok ) {
					throw new Error( res.errMsg );
				}
				var r,data = res.data;
				var optionsStr = "<option value=''>...</option>";
				for ( r of data ) {
					optionsStr += "<option value='" + r.ID + "'>" + r.Category + "</option>"
				}
				var t, catTypes = $( table ).find( "select[class='CatType']");
				$scope.selectedOptions = data;
				for( t of catTypes ) {
					$( t ).html( optionsStr );
				}
				$scope.modalScope.close();
			} )
			.caught( function( err ){
				$scope.modalScope.alert( "Message", err.message, "error");
			} )
			
		};
		
		$scope.changeCatType = function( e, el ) {
			if( !el ) {
				return;
			}
			var table = el.parentNode.parentNode.parentNode.parentNode;
			var row = el.parentNode.parentNode.parentNode;
			var val = $(el).val();
			$scope.selectedCatType = val;
			var t, catTypes = $( table ).find( "select[class='CatType']");
			for( t of catTypes ) {
				$( t ). val( val );
			}
		};
		
		$scope.isInvoiceChanged = function( e, el ) {
			if( !el ) {
				return
			}
			var table = el.parentNode.parentNode.parentNode.parentNode;
			var row = el.parentNode.parentNode.parentNode;
			
			var r, h, hiddenElls = $( table ).find( "label[class='hiddenCell']");
			for( h of hiddenElls ) {
				$( h ).css("display", "none")
			}
			
			if( $( row ).find( "p[class=name]").length ) {
				var fName = $( row ).find( "p[class=name]")[0].innerHTML;
				$("#invoiceName").val( fName );
			}
			if( $( row ).find( "label[class='hiddenCell']").length ) {
				for( r of $( row ).find( "label[class='hiddenCell']") ) {
					$( r ).css("display", "block");
				}
			}
		};
		$scope.invoiceDropzone.on("addedfile", function( file ) {
			$scope.fileCounts = $scope.invoiceDropzone.getQueuedFiles().length;
			if( $scope.invoiceDropzone.getQueuedFiles().length > 0 ) {
				var f, files = $scope.invoiceDropzone.getQueuedFiles();
				for ( f of files ) {
					if( f.name == file.name ){
						$scope.invoiceDropzone.removeFile(f);
						break;
					}
				}
			}
			setTimeout( function(){
				
				if( $scope.invoiceDropzone.getQueuedFiles().length > 0 ) {
					$scope.disabledUploadAll = false;
					setTimeout( function(){
						$scope.$apply(); 
						if( $scope.radioChangeAdded == 0 ) {
							
							$( document ).on( "change", "input[type=radio]", function( e ) {
								$scope.isInvoiceChanged( e, this );
							} );
							$( document ).on( "change", "select[class='DocType']", function( e ) {
								$scope.changeDocType( e, this );
							} );
							$( document ).on( "change", "select[class='CatType']", function( e ) {
								$scope.changeCatType( e, this );
							} );
						}
						$scope.isInvoiceChanged( null, $("input[type=radio]:checked")[0] );
						if( $scope.selectedDocType ) {
							var val = $scope.selectedDocType;
							var t, docTypes = $( document ).find( "select[class='DocType']" );
							for( t of docTypes ) {
								$( t ). val( val );
							}
						}
						if( $scope.selectedOptions ) {
							var r, optionsStr = "<option value=''>...</option>";
							for ( r of $scope.selectedOptions ) {
								if( r.ID == $scope.selectedCatType ){
									optionsStr += "<option value='" + r.ID + "' selected>" + r.Category + "</option>"
									continue;
								} 
								optionsStr += "<option value='" + r.ID + "'>" + r.Category + "</option>"
							}
							var t, catTypes = $( document ).find( "select[class='CatType']");
							for( t of catTypes ) {
								$( t ).html( optionsStr );
							}
						}
						$scope.radioChangeAdded++;
					} );
				}
			}, 100 );
		});
		$scope.uploadUrgentInvoicesMarkAsInvoice = function(){
			return Promise.resolve( $.ajax( {
				type: "POST",
				url: gv_vars.urlPrefix,
				data: {
					"func"	:	"kpofin.uploadUrgentInvoicesMarkAsInvoice",
					"newNodeID":	$scope.invoiceNodeID,
					"CatType":$scope.CatType,
					"DocType":$scope.DocType
				},
			}) )
			.then( function( res ){
				if( res.ok ) {
					return res
				} else {
					throw new Error( ( res.errMsg ) ? res.errMsg : "Incorrect request function." );
				}
			} )
		};
		$scope.invoiceDropzone.on( "complete", function( file ) {
			if( this.getUploadingFiles().length === 0 && this.getQueuedFiles().length === 0 ) {
				
				$scope.disabledUploadAll = true;
				$scope.disabledNext = false;
				if( $scope.invoiceNodeID ) {
					return $scope.uploadUrgentInvoicesMarkAsInvoice()
					.then( function( res ) {
						
						if( !res.ok ){
							throw new Error( res.errMsg );
						}
						
						$scope.relocate = res.relocate;
						
						if( $scope.relocate ) {
							$scope.srcNodeName = res.relocate.srcNodeName;
							$scope.newNodeID = res.relocate.newNodeID;
							$scope.relocationsStr = res.relocate.copyToAbrs;
							return Promise.resolve( $.ajax( {
								type: "POST",
								url: gv_vars.urlPrefix,
								data: {
									"func"	:	"kpofin.relocateAftrerFinishedFCWF",
									"srcNodeName":	$scope.srcNodeName,
									"newNodeID":	$scope.newNodeID,
									"relocationsStr":	$scope.relocationsStr
								},
							}) )
							.then( function( res ){
								if( res.ok ) {
									$scope.modalScope.alert( "Message", "Memorandum successfully created and moved.", "message");
									setTimeout( function(){
										$scope.$apply();
									} );
								} else {
									throw new Error( res.errMsg );
								}
							} )
							
						} else {
							$scope.modalScope.alert( "Message", "Memorandum successfully created and Approval WF started.", "message");
							setTimeout( function(){
								$scope.$apply();
							} );
						}
					} )
					.caught( function( err ) {
						$scope.modalScope.alert( "Message", "Error in process moving memorandum. " + err.message, "message");
					} )
					.finally( function(){
						setTimeout( function(){
							setTimeout( function(){
								$scope.$apply();
							} );
						});
					} )
				} else {
					$scope.modalScope.alert( "Message", "Invoice node is undefined", "error");
						setTimeout( function(){
							$scope.$apply();
						} );
				}
			}
		});
		
		$scope.invoiceDropzone.on( "removedfile", function( file ) {
			$scope.allInvoices -= 1;
			if ( this.getQueuedFiles().length == 0 ) {
				$scope.disabledUploadAll = true;
				$scope.disabledNext = true;
			}
			setTimeout( function(){	$scope.$apply(); } );
		});
		
	};
	
	$scope.uploadAll = function() {
		if( !$scope.selectedDocType ) {
			$scope.modalScope.alert( "Message", "Please select document type.", "error" );
			return;
		}
		if( !$scope.selectedCatType ) {
			$scope.modalScope.alert( "Message", "Please select Category of memo.", "error" );
			return;
		}
		$scope.modalScope.loading( "Please, wait." );
		
		$scope.invoiceDropzone.processQueue();
		$scope.disabledUploadAll = true;
		setTimeout( function(){	$scope.$apply(); } );
	};
	
	$timeout(function() {
		$scope.init();
	});
} );