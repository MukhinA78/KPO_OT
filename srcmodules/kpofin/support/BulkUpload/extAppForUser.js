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
	
	$scope.previewInvoiceNode = document.querySelector("#invoice_template");
	$scope.previewInvoiceNode.id = "";
	$scope.previewInvoiceTemplate = $scope.previewInvoiceNode.parentNode.innerHTML;
	
	//
	$scope.uploadedInvoices = 0;
	$scope.allInvoices = 0;
	$scope.disabledUploadAll = true;
	$scope.disabledNext = true;
		
	$scope.invoiceDropzone = new Dropzone("#uploadInvoicesForm", { // Make the whole body a dropzone
		url: gv_vars.urlPrefix,
		createImageThumbnails: false,
		previewTemplate: $scope.previewInvoiceTemplate,
		acceptedFiles: ".pdf",
		parallelUploads: 1,
		maxFiles: 200,
		autoProcessQueue: false,
		clickable: "#uploadInvoicesForm",
		previewsContainer: "#invoices_preview", // Define the container to display the previews
		params: {"func":"kpofin.uploadExternalInvoicesForUser"},
		init: function() {
			this.on("sending", function(file, xhr, formData) {
				var e = $(file.previewElement).find('.DocType');
				
				formData.append("DocType", e.val() );
				
				e = $(file.previewElement).find('.selected-id');
				if( e.val() ) {
					formData.append("VendorID", e.val() );
				}
			});
			this.on('success', function( file, res ){
				var ct = file.xhr.getResponseHeader("content-type") || "";
				if (ct.indexOf('html') > -1) {
					$scope.modalScope.loading( "Error dispatching request. You maybe need to log in...");
				}
				if (ct.indexOf('json') > -1) {
					if(res.ok){c
						//$( file.previewElement ).css("background","lightgreen");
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
			/*
			var e = $(file.previewElement).find('.RoleType');
			
			var go = true;
			if( !e.val() ) {
				$(file.previewElement).addClass("dz-error").find('.error-message').text("Type isn't filled.");
				$scope.modalScope.close();
				go = false;
			}
			if( $(file.previewElement).find('.AccountantID').val() ||
					$(file.previewElement).find('.SeniorAccountantID').val() ||
					$(file.previewElement).find('.SectionHeadID').val() ) {
				$(file.previewElement).addClass("dz-error").find( '.error-message').text("Recipient isn't field" );
				$scope.modalScope.close();
				go = false
			}
			if( go ) {*/
				$scope.allInvoices += 1;
				done();
				setTimeout( function(){	$scope.$apply(); } );
			//}
		}
	});
	
	$scope.back = function(){
		window.location.href = gv_vars.nextUrl;
	};
	
	$scope.validateForm = function() {
	    let isFormInvalid = false;
	
	    document.querySelectorAll('.file-row').forEach(row => {
	        const docType = row.querySelector('.DocType');
	        const hiddenInput = row.querySelector('.selected-id');
	        const textInput = row.querySelector('.search-input');
	
	        if (!docType || !hiddenInput || !textInput) return;
			
			const selectedOption = docType.options[docType.selectedIndex];
	        const isRequired = selectedOption && selectedOption.classList.contains('VendorRequired');
	        const hasNoSelection = !hiddenInput.value.trim();
	
	        // Поле ошибочно, если: оно обязательно И ничего не выбрано из списка
	        if (isRequired && hasNoSelection) {
	            isFormInvalid = true;
	            textInput.classList.add('required-error');
	            textInput.title = "Required field";
	        } else {
	            textInput.classList.remove('required-error');
	            textInput.removeAttribute('title');
	        }
	    });
		
		if ($scope.invoiceDropzone.getQueuedFiles().length > 0 ) {
		    $scope.disabledUploadAll = isFormInvalid;
		    setTimeout( function(){	$scope.$apply(); } );
	    }
	};
	$scope.init = function() {
		
		$scope.previewInvoiceNode.parentNode.removeChild($scope.previewInvoiceNode);
		$scope.invoiceDropzone.on("processing", function() {
			this.options.autoProcessQueue = true;
		});
		
		$scope.invoiceDropzone.on("queuecomplete", function() {
			this.options.autoProcessQueue = false;
		});
		
		document.addEventListener('click', (e) => {
		    
		    const clickedContainer = e.target.closest('.search-container');
		    
		    document.querySelectorAll('.search-container').forEach(container => {
		        const input = container.querySelector('.search-input');
		        const hidden = container.querySelector('.selected-id');
		        const list = container.querySelector('.results-list');
		
		        if (container !== clickedContainer) {
		            
		            list.style.display = 'none';
		            
		            if (!hidden.value) {
		                input.value = "";
		            }
		        }
		    });
		});
		
		$scope.invoiceDropzone.on("addedfile", function( file ) {
			setTimeout( function(){
				$scope.validateForm();
				const docType = $( file.previewElement ).find( ".DocType" )[0];
				docType.addEventListener('change', (e) => {
				         $scope.validateForm();
				});
				
				const input = $( file.previewElement ).find( ".search-input" )[0];
				const hiddenInput = $( file.previewElement ).find( ".selected-id" )[0];
				const list = $( file.previewElement ).find( ".results-list" )[0]
				
				let timer;
				input.addEventListener('input', () => {
				    clearTimeout(timer);
				    hiddenInput.value = ""; 
				    $scope.validateForm();
				    const val = input.value.trim();
					let url = '/otcs/cs.exe?func=kpodictionaries.getLiveSearchDataForAttribute&currentDictionaryID=42034&DictionaryTableName=KPO_FIN_InvoiceBinVendors&CurrentPrimaryKey=Attr_RecordID&query='+ 
								val + '&page=1&start=0&limit=25';
				
				    if (val.length < 2) {
				        list.style.display = 'none';
				        return;
				    }
				
				    timer = setTimeout(() => {
				        fetch(url)
				            .then(res => res.json())
				            .then(response => {
				                if (!response.ok) {
				                    console.error("Ошибка API:", response.errMsg);
				                    list.style.display = 'none';
				                    return;
				                }
				
				                const items = response.data || [];
				                list.innerHTML = '';
				                
				                if (items.length > 0) {
				                    items.forEach(item => {
				                        const li = document.createElement('li');
				                        li.textContent = item.name;
				                        
				                        li.onclick = () => {
				                            input.value = item.name;
				                            hiddenInput.value = item.id;
				                            list.style.display = 'none';
				                            $scope.validateForm();
				                        };
				                        
				                        list.appendChild(li);
				                    });
				                    list.style.display = 'block';
				                } else {
				                    list.style.display = 'none';
				                }
				            })
				            .catch(err => {
				                console.error("Ошибка сети или сервера:", err);
				                list.style.display = 'none';
				            });
				    }, 300);
				});
				
				if ($scope.invoiceDropzone.getQueuedFiles().length > 0 ) {
					//$scope.disabledUploadAll = false;
					setTimeout( function(){	$scope.$apply(); } );
				}
			}, 100 );
		});
		
		$scope.invoiceDropzone.on("complete", function( file ) {
			if( this.getUploadingFiles().length === 0 && this.getQueuedFiles().length === 0 ) {
				$scope.modalScope.close();
				//$scope.disabledUploadAll = true;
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
		$("#application").on("change", ".RoleType", function( event ) {
			$scope.changeUploadType( event );
			console.log( event );
		} );
	};
	
	$scope.uploadAll = function() {
		$scope.modalScope.loading( "Please, wait.");
		$scope.invoiceDropzone.processQueue();
		$scope.disabledUploadAll = true;
		setTimeout( function(){	$scope.$apply(); } );
	};
	
	$scope.initInterval = window.setInterval( function() {
		
		if( $scope.modalScope && $scope.modalScope.loading ) {
			window.clearInterval( $scope.initInterval );
			$scope.init();
		}
	}, 10 );
} );