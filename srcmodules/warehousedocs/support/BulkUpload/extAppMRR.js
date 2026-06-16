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
					'height': ( newValue.h - 320 ),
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
	$scope.invAccountants = [{id:'0', name:'empty'}];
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
		params: {"func":"warehousedocs.uploadMRR", "sessionID":$scope.getSessionID()},
		init: function() {
			this.on("sending", function(file, xhr, formData) {
				var e = $(file.previewElement).find('.MRRType');
				if( e.val() ) {
					formData.append("MRRType", e.val() );
				}
			});
			this.on('success', function( file, res ){
				var ct = file.xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
					$scope.modalScope.loading( "Error dispatching request. You maybe need to log in...");
				}
				if (ct.indexOf('json') > -1) {
					
					if(res.ok){
						//$( file.previewElement ).css("background","lightgreen");
						$( file.previewElement ).find( ".dz-ok" ).css( 'display', 'block' );
						$( file.previewElement ).find( ".button.cancel" ).css( 'display', 'none' );
						var _name = $( file.previewElement ).find( ".name" ).html();
						$( file.previewElement ).find( ".name" ).html( "<a href=" + res.node.url + " target='_blank' style='cursor:pointer;'>" + _name +"</a>" );
						$scope.uploadedInvoices += 1;
					} else {
						$(file.previewElement).addClass("dz-error").find('.error-message').text( ( res.status ) ? res.status : res.errMsg );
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
	
	$scope.init = function() {
		
		$scope.previewInvoiceNode.parentNode.removeChild($scope.previewInvoiceNode);
		$scope.invoiceDropzone.on("processing", function() {
			this.options.autoProcessQueue = true;
		});
		
		$scope.invoiceDropzone.on("queuecomplete", function() {
			this.options.autoProcessQueue = false;
		});
		
		$scope.invoiceDropzone.on("addedfile", function( file ) {
			setTimeout( function(){
				
				if ($scope.invoiceDropzone.getQueuedFiles().length > 0 ) {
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
			if (this.getQueuedFiles().length == 0) {
				$scope.disabledUploadAll = true;
				$scope.disabledNext = true;
			}
			setTimeout( function(){	$scope.$apply(); } );
		});
	};
	
	$scope.uploadAll = function() {
		$scope.modalScope.loading( "Please, wait.");
		$scope.invoiceDropzone.processQueue();
		$scope.disabledUploadAll = true;
		setTimeout( function(){	$scope.$apply(); } );
	};
	
	$scope.next = function() {
		
		window.location.href = gv_vars.urlPrefix + "?func=kpofin.processInvoices&sessionID=" + $scope.getSessionID();
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} );