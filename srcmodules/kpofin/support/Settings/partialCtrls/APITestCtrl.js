app.controller('APITestCtrl', function($scope, $timeout) {
	gvars.controllerInstances['APITestCtrl'] = $scope;
	app.controllers['APITestCtrl'] = $scope;
	var scopeBody = {
		isInit: false,
		gv : gvars,
		bodyes: {
			changeInvoiceStatus : JSON.stringify({
				"PostingYear" : "2024",
				"FI" : "12345678910",
				"userAcc" : "MukhiAl",
				"Status" : "Completed"
			}),
			setInvoiceFI : JSON.stringify({
				"DataID" : "12345",
				"FI" : "12345678910",
				"PostingYear" : "2024",
				"Currency": "KZT",
				"userAcc" : "MukhiAl",
				"DepartmentCode" : ""
			}),
			uploadInvoiceDocumentByReferenceBody : JSON.stringify({
				"Reference" : "12345",
				"userAcc" : "MukhiAl",
				"fileContent" : "BASE64_DATA",
				"fileName" : "uploadTest.pdf",
				"fileType" : "application/pdf"
			})
		},
		responses: {
			changeInvoiceStatus : JSON.stringify({
				"ok" : true
			}),
			setInvoiceFI : JSON.stringify({
				"ok" : true
			}),
			uploadInvoiceDocumentByReferenceBody : JSON.stringify({
				"ok" : true
			})
		},
		init : function() {
			
			$scope.initData();
			setTimeout(function() {$scope.$apply();});
		},
		
		callUploadInvoiceDocumentByReferenceBody : function() {
			
			$scope.modalScope.confirm("Message", "Are You Sure?", "question")
			.then(function(ok) {
				
				if (ok) {
					$scope.modalScope.loading("Please, wait.");
					let params = JSON.parse($scope.bodyes.uploadInvoiceDocumentByReferenceBody);
					let reference = params.Reference;
					let userAcc = params.userAcc;
					let fileContent = params.fileContent;
					let fileName = params.fileName;
					let fileType = params.fileType;
					
					return Promise.resolve($.ajax({
						type: "POST",
						url: `${gvars.url}/api/v2/fin/UploadInvoiceDocumentByReference/${reference}`,
						data : {
							'userAcc' : userAcc,
							"fileContent" : fileContent,
							"fileName" : fileName,
							"fileType" : fileType
						},
						headers: {
							OTCSticket: decodeURIComponent($.cookie('LLCookie'))
						}
					}))
					.then(function(res) {
						if(res.results.ok) {
							
							$scope.responses.uploadInvoiceDocumentByReferenceBody = JSON.stringify(res.results);
						} else {
							
							$scope.responses.uploadInvoiceDocumentByReferenceBody = "ERROR: " + res.results.errMsg;
						}
					})
					.caught(function(err) {
						
						$scope.responses.changeInvoiceStatus = "ERROR: " + err.responseJSON.error;
					})
				}
			})
			.finally(function() {
							
				$scope.modalScope.close();
				$timeout(() => {$scope.$apply();});
			})
		},
		
		callChangeInvoiceStatus : function() {
			
			$scope.modalScope.confirm("Message", "Are You Sure?", "question")
			.then(function(ok) {
				if (ok) {
					$scope.modalScope.loading("Please, wait.");
					let fi = JSON.parse($scope.bodyes.changeInvoiceStatus).FI;
					let py = JSON.parse($scope.bodyes.changeInvoiceStatus).PostingYear;
					return Promise.resolve($.ajax({
						type: "POST",
						url: `${gvars.url}/api/v2/fin/ChangeInvoiceStatus/${py}/${fi}`,
						data : {
							'userAcc' : JSON.parse($scope.bodyes.changeInvoiceStatus).userAcc,
							"Status" : JSON.parse($scope.bodyes.changeInvoiceStatus).Status
						},
						headers: {
							OTCSticket: decodeURIComponent($.cookie('LLCookie'))
						}
					}))
					.then(function(res) {
						if(res.results.ok) {
							
							$scope.responses.changeInvoiceStatus = JSON.stringify(res.results);
						} else {
							
							$scope.responses.changeInvoiceStatus = "ERROR: " + res.results.errMsg;
						}
					})
					.caught(function(err) {
						
						$scope.responses.changeInvoiceStatus = "ERROR: " + err.responseJSON.error;
					})
				}
			})
			.finally(function() {
				
				$scope.modalScope.close();
				$timeout(() => {$scope.$apply();});
			})
		},
		
		callSetInvoiceFI : function() {
			
			$scope.modalScope.confirm("Message", "Are You Sure?", "question")
			.then(function(ok) {
				if (ok) {
					$scope.modalScope.loading("Please, wait.");
					let fi = JSON.parse($scope.bodyes.setInvoiceFI).FI;
					let dataId = JSON.parse($scope.bodyes.setInvoiceFI).DataID;
					let py = JSON.parse($scope.bodyes.setInvoiceFI).PostingYear;
					return Promise.resolve($.ajax({
						type: "POST",
						url: `${gvars.url}/api/v2/fin/SetInvoiceFI/${dataId}/${fi}/${py}`,
						data : {
							'userAcc' : JSON.parse($scope.bodyes.setInvoiceFI).userAcc,
							"DepartmentCode" : JSON.parse($scope.bodyes.setInvoiceFI).DepartmentCode,
							"Currency" : JSON.parse($scope.bodyes.setInvoiceFI).Currency
						},
						headers: {
							OTCSticket: decodeURIComponent($.cookie('LLCookie'))
						}
					}))
					.then(function(res) {
						if(res.results.ok) {
							
							$scope.responses.setInvoiceFI = JSON.stringify(res.results);
						} else {
							
							$scope.responses.setInvoiceFI = "ERROR: " + res.results.errMsg;
						}
					})
					.caught(function(err) {
						
						$scope.responses.setInvoiceFI = "ERROR: " + err.responseJSON.error;
					})
				}
			})
			.finally(function() {
				
				$scope.modalScope.close();
				$timeout(() => {$scope.$apply();});
			})
		},
		
		initData : function() {
			$scope.settings = gvars.SAPSettings;
		}
	};
	$timeout(function() {
		$scope = $.extend($scope, scopeBody);
		$scope.init();
	});
})