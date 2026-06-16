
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
	$scope.sessionID = crypto.randomUUID();
	var previewInvoiceNode = document.querySelector("#invoice_template");
	previewInvoiceNode.id = "";
	$scope.previewInvoiceTemplate = previewInvoiceNode.parentNode.innerHTML;
	previewInvoiceNode.parentNode.removeChild(previewInvoiceNode);
	//
	var previewXMLNode = document.querySelector("#xml_template");
	previewXMLNode.id = "";
	$scope.previewXMLTemplate = previewXMLNode.parentNode.innerHTML;
	previewXMLNode.parentNode.removeChild(previewXMLNode);
	
	$scope.disabledUploadAll = true;
	$scope.disabledNext = true;
	$scope.getSessionID = function() {
		return $scope.sessionID;
	};
	$scope.uploadedInvoices = 0;
	$scope.allInvoices = 0;
	$scope.uploadedXML = 0;
	$scope.allXML = 0;
	$scope.invoiceDropzone = new Dropzone("#uploadInvoicesForm", { // Make the whole body a dropzone
		url: gv_vars.urlPrefix,
		parallelUploads: 20,
		createImageThumbnails: false,
		previewTemplate: $scope.previewInvoiceTemplate,
		acceptedFiles: ".pdf",
		parallelUploads: 1,
		maxFiles: 200,
		autoProcessQueue: false,
		clickable: "#uploadInvoicesForm",
		previewsContainer: "#invoices_preview", // Define the container to display the previews
		params: {"func":"kpofin.uploadLocalInvoices", "sessionID":$scope.getSessionID()},
		init: function() {
			this.on('success', function( file, res ){
				var ct = file.xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
					$scope.modalScope.loading( "Error dispatching request. You maybe need to log in..." );
				}
				if (ct.indexOf( 'json' ) > -1) {
					if( res.ok ) {
						//$( file.previewElement ).css("background","lightgreen");
						$( file.previewElement ).find( ".dz-ok" ).css( 'display', 'block' );
						$( file.previewElement ).find( ".button.cancel" ).css( 'display', 'none' );
						$scope.uploadedInvoices += 1;
					} else {
						$(file.previewElement).addClass("dz-error").find( '.error-message' ).text( res.status );
					}
				}
				
			});
		},
		accept: function(file, done) {
			$scope.allInvoices += 1;
			//if (file.name.match('^[eE][sS][fF]-[0-9]+-[0-9]+-[0-9]+\.[pP][dD][fF]$')){
				done();
			//} else {
			//	$(file.previewElement).addClass("dz-error").find('.error-message').text(gv_vars.tr.TheFileNameDoesNotMatchTheTemplate);
			//}
			setTimeout( function(){	$scope.$apply(); } );
		}
	});
	$scope.xmlDropzone = new Dropzone("#uploadXMLForm", { // Make the whole body a dropzone
		url: gv_vars.urlPrefix,
		parallelUploads: 20,
		createImageThumbnails: false,
		previewTemplate: $scope.previewXMLTemplate,
		acceptedFiles: ".xml",
		parallelUploads: 1,
		maxFiles: 200,
		autoProcessQueue: false,
		clickable: "#uploadXMLForm",
		previewsContainer: "#xml_preview", // Define the container to display the previews
		params: {"func":"kpofin.uploadXML", "sessionID":$scope.getSessionID()},
		init: function() {
				this.on('success', function( file, res ){
					var ct = file.xhr.getResponseHeader("content-type") || "";
					if (ct.indexOf('html') > -1) {
						alert("Error dispatching request. You maybe need to log in...");
					}
					if (ct.indexOf('json') > -1) {
						if(res.ok){
							//$( file.previewElement ).css("background","lightgreen");
							$( file.previewElement ).find( ".dz-ok" ).css( 'display', 'block' );
							$( file.previewElement ).find( ".button.cancel" ).css( 'display', 'none' );
							$scope.uploadedXML += 1;
						} else {
							$(file.previewElement).addClass("dz-error").find('.error-message').text(res.status);
						}
					}
				});
			},
			accept: function(file, done) {
				$scope.allXML += 1;
				done();
			}
	});
	$scope.back = function(){
		window.location.href = gv_vars.nextUrl;
	};
	$scope.init = function() {
		$scope.invoiceDropzone.on("processing", function() {
			this.options.autoProcessQueue = true;
		});
		
		$scope.invoiceDropzone.on("queuecomplete", function() {
			this.options.autoProcessQueue = false;
		});
		
		$scope.invoiceDropzone.on("addedfile", function( file ) {
			setTimeout( function(){
				if ($scope.invoiceDropzone.getQueuedFiles().length > 0 && $scope.xmlDropzone.getQueuedFiles().length > 0) {
					$scope.disabledUploadAll = false;
					setTimeout( function(){	$scope.$apply(); } );
				}
			}, 100 );
		});
		$scope.invoiceDropzone.on("complete", function( file ) {
			if( this.getUploadingFiles().length === 0 && this.getQueuedFiles().length === 0 ) {
				$scope.modalScope.close();
				$scope.disabledUploadAll = true;
				$scope.disabledNext = false;
				setTimeout( function(){	$scope.$apply(); } );
			}
		});
		
		$scope.invoiceDropzone.on("removedfile", function( file ) {
			$scope.allInvoices -= 1;
			if (this.getQueuedFiles().length == 0 && $scope.uploadedInvoices == 0) {
				$scope.disabledUploadAll = true;
				$scope.disabledNext = true;
			}
			setTimeout( function(){	$scope.$apply(); } );
		});
		
		$scope.xmlDropzone.on("processing", function() {
			this.options.autoProcessQueue = true;
		});
		
		$scope.xmlDropzone.on("queuecomplete", function() {
			this.options.autoProcessQueue = false;
			$scope.uploadInvoices();
		});
		
		$scope.xmlDropzone.on("addedfile", function( file) { 
			setTimeout( function(){
				if ($scope.invoiceDropzone.getQueuedFiles().length > 0 && $scope.xmlDropzone.getQueuedFiles().length > 0) {
					$scope.disabledUploadAll = false;
					setTimeout( function(){	$scope.$apply(); } );
				}
			}, 100 );
		});
		
		$scope.xmlDropzone.on("removedfile", function(file) {
			$scope.allXML -= 1;
			if (this.getQueuedFiles().length == 0) {
				$scope.disabledUploadAll = true;
				$scope.disabledNext = true;
			}
			setTimeout( function(){	$scope.$apply(); } );
		});
	};
	$scope.uploadXML = function() {
		$scope.modalScope.loading( "Please, wait.");
		$scope.xmlDropzone.processQueue();
	}

	$scope.uploadInvoices = function(){
		$scope.invoiceDropzone.processQueue();
		$scope.disabledUploadAll = true;
		setTimeout( function(){	$scope.$apply(); } );
	}

	$scope.uploadAll = function() {
		$scope.uploadXML();
	}

	$scope.next = function() {
		window.location.href = gv_vars.urlPrefix + "?func=kpofin.processInvoices&sessionID=" + $scope.getSessionID() + "&nextUrl=" + encodeURIComponent( gv_vars.nextUrl );
	}
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} );