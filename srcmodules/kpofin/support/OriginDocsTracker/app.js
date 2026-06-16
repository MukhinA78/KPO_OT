var app = angular.module('trackerApp', [ 'MavAngularDirectives', 'Directives', 'Directives2' ]);

app.controller('mainCtrl', function($scope, $sce, $timeout, $controller) {
	
	var scopeBody = {
		disableAsync: false,
		exportToExelAsync:function(){
			$scope.disableAsync = true;
			setTimeout(() => $scope.$apply());
			var filter = $("#InvTablePanelID").jsGrid("getFilter");
			$scope.modalScope.loading("Please, wait.");
			return Promise.resolve($.ajax({
				type : "POST",
				url : g_vars.urlPrefix,
				data : {
					"func"		: "kpofin.generateXlsxAsyncReport",
					"allData"	: true,
					"filter"	: {
						"Name"			: filter.Name,
						"WFStatus"		: filter.WFStatus,
						"PostingYearID"	: filter.PostingYearID,
						"FI"			: filter.FI,
						"DepCodeID"		: filter.DepCodeID,
						"Initiator"		: filter.Initiator,
						"Archivist"		: filter.Archivist,
						"pageIndex"		: 0,
						"pageSize"		: 0
					}
				}
			}))
			.then((res) => {
				
				$scope.modalScope.close();
				if (!res.ok) {
					
					throw new Error(res.errMsg)
				}
				$scope.modalScopeHtml.alert("", $sce.trustAsHtml(`
					<div align='center'><b style='color: blue'>The report has been sent for generation.</b></br>
					Once the process is complete, you will receive a <b style='color: blue'>e-mail</b> notification
					and will be able to download the report.
					</div>`), "")
			})
			.caught((err) => $scope.modalScope.alert("Error", err.message, "error"));
		},
		exportToExel:function(){
			$scope.disableAsync = false;
			setTimeout(() => $scope.$apply());
			var filter = $("#InvTablePanelID").jsGrid("getFilter");
			$scope.modalScope.loading("Please, wait.");
			return Promise.resolve($.ajax({
				type : "POST",
				url : g_vars.urlPrefix,
				data : {
					"func"		: "kpofin.getTrackerData",
					"allData"	: true,
					"filter"	: {
						"Name"			: filter.Name,
						"WFStatus"		: filter.WFStatus,
						"PostingYearID"	: filter.PostingYearID,
						"FI"			: filter.FI,
						"DepCodeID"		: filter.DepCodeID,
						"Initiator"		: filter.Initiator,
						"Archivist"		: filter.Archivist,
						"pageIndex"		: 0,
						"pageSize"		: 0
					}
				}
			}))
			.then((res) => {
				$scope.modalScope.close();
				if (!res.ok) {
					
					throw new Error(res.errMsg)
				}
				var repRecords =[];
				_.forEach(res.data, function(rec) {
					repRecords.push({
						Link : `${location.origin}/otcs/cs.exe?func=ll&objaction=browse&objid=${rec.DataID}`,
						Name : rec.Name,
						"Documents Type": rec.Documents,
						Location : rec.Location,
						Initiator : rec.Initiator,
						Initiated : rec.Initiated,
						Archivist : rec.Archivist,
						"Archive Accepted" : rec.ArchiveAccepted,
						Department : rec.DepCode,
						WFStatus : rec.WFStatus,
						PostingYear : rec.PostingYear,
						FI : rec.FI,
						StepName : rec.StepName
					});
				});
				var filename='XLSReports.xlsx';
				var ws = XLSX.utils.json_to_sheet(repRecords);
				var i = 0;
				for (i = 1; i<=repRecords.length; i++) {
					ws[ 'A' + (i + 1) ].l = {Target:ws[ 'A' + (i + 1) ].v};
					ws[ 'A' + (i + 1) ].v = "open"
				}
				
				var wb = XLSX.utils.book_new();
				XLSX.utils.book_append_sheet(wb, ws, "People");
				XLSX.writeFile(wb,filename);
				//var sn = wb.SheetNames;
				//var ws = wb.Sheets[sn[0]]
				//var res  = XLSX.utils.sheet_to_json(ws);
				return null;
			})
			.caught((err) => $scope.modalScope.alert("Error", err.message, "error"));
		},
		loadInvGridData : function(filter) {
			
			$scope.disableAsync = false;
			setTimeout(() => $scope.$apply());
			return Promise.resolve($.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data:{
					"func":"kpofin.getTrackerData",
					"filter":filter
				}
			}))
			.then((res) => {
				
				if (!res.ok){
					
					throw new Error(res.errMsg);
				}
				
				return Promise.resolve({data:res.data, itemsCount: res.itemsCount});
			})
		},
		showConfirmDialog : function(item) {
			$scope.item = item;
			return $scope.docsScope.show()
			.then(function(res) {
				if (res) {
					setTimeout(() => $scope.init());
				}
			})
			.caught((err) => $scope.modalScope.alert("Error", err.message, "error"));
		},
		findDocuments : function() {
			
			$("#InvTablePanelID").jsGrid("openPage", 1);
			$("#InvTablePanelID").jsGrid("loadData");
		},
		stopWF : function(workId, userId) {
			return Promise.resolve($.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data: {"workId":workId, "userId": userId, "func" : "kpofin.stopTrackerWF"},
			}))
			.then((res) => {
				if(!res.ok){
					throw new Error(res.errMsg);
				}
				return res;
			});
		},
		deleteWF : function(workId, userId, compaundId) {
			return Promise.resolve($.ajax({
				type: "POST",
				url: g_vars.urlPrefix,
				data: {"workId":workId, "userId": userId, "compaundID": compaundId, "func" : "kpofin.deleteTrackerWF"},
			}))
			.then((res) => {
				if(!res.ok){
					throw new Error(res.errMsg);
				}
				return res;
			});
		},
		init : function() {
			
			$("#InvTablePanelID").jsGrid({
				width: "100%",
				height: "100%",
				filtering: true,
				editing: false,
				sorting: true,
				paging: true,
				pageLoading: true,
				autoload: false,
				pageSize: 30,
				pagerFormat: "current page: {pageIndex} &nbsp;&nbsp; {first} {prev} {pages} {next} {last} &nbsp;&nbsp; total pages: {pageCount} total items: {itemCount}",
				pagePrevText: "<",
				pageNextText: ">",
				pageFirstText: "<<",
				pageLastText: ">>",
				pageNavigatorNextText: "&#8230;",
				pageNavigatorPrevText: "&#8230;",
				fields: [ {
					name: "Name", title: "Name", type: "text", width: 'auto',
					itemTemplate: function(value, item) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var link= g_vars.urlPrefix + "?func=ll&objId=" + item.DataID + "&objAction=attrvaluesedit&version=1&nexturl=";
						var $customView = $("<a href='" + link + "'><img src='/img/kpofin/img/document.png' style='width:16px;height:16px;'></a><a href='" + link + "' target='_blank' style='margin-left:5px;'>" + value + "</a>");
						return $result.add($customView);
					}
				}, {
					name: "Documents",
					title: "Documents Type",
					type: "text",
					filtering: false,
					align:'center',
					width: '300',
					itemTemplate: function(value, item) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView
						if (value) {
							$customView = $("<span>" + value + "</span>");
						}
						return $result.add($customView);
					}
				}, {
					name: "Location",
					title: "Location",
					type: "text",
					filtering: false,
					width: 80,
					align:'center',
					itemTemplate: function(value, item) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customView = $("<span style='font-weight: bold;'>" + value + "</span>");
						return $result.add($customView);
					}
				}, {
					name: "Initiator",
					title: "Initiator",
					type: "user",
					width: 140,
					align:'left'
				}, {
					name: "Archivist",
					title: "Archivist",
					type: "user",
					width: 140,
					align:'left'
				}, {
					name: "DepCodeID",
					title: "Department",
					type: "select",
					"items": g_vars.depFilter,
					valueField: "id",
					textField: "name",
					width: 80
					
				}, {
					type: "select",
					"items": [
						{"id" : "","name" : "all"},
						{"id" : "IN PROCESS", "name" : "In process"},
						{"id" : "COMPLETED", "name" : "Completed"},
						{"id" : "STOPPED", "name" : "Stopped"},
						{"id" : "ARCHIVED", "name" : "Archived"},
						{"id" : "EMPTY", "name" : "- Empty -"}],
					valueField: "id",
					textField: "name",
					name: "WFStatus",
					title: "WF Status",
					width: 150,
					align:'center',
					itemTemplate: function(value, item) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customButton;
						item.WFStatus = (item.WFStatus)?item.WFStatus:'';
						if (item.WFStatus && item.WFStatus == 'Completed') {
							$customButton = $("<img src='/img/kpofin/img/check.png' alt='Original Tracking Done' title='Originals accepted by Archive' width='16' height='16' border='0' style='margin-left:5px;'> " + "<span style='font-weight: bold;'>" + item.WFStatus + "</span>");
						} else if (item.WFStatus){
							$customButton = $("<img src='/img/kpofin/img/In_Progress.png' alt='Original Tracking In progress' title='Originals in progress of workflow' width='16' height='16' border='0' style='margin-left:5px;'> " + "<span style='font-weight: bold;'>" + item.WFStatus + "</span>");
						} else {
							
						}
						
						return $result.add($customButton);
					}
				}, {
					name: "PostingYearID",
					title: "Posting year",
					type: "multiselect",
					"items": g_vars.yearsFilter,
					valueField: "id",
					textField: "name",
					multiple: "multiple",
					width: 100
				}, {
					name: "FI", title: "FI number", type: "text", width: '100'
				}, {
					type: "control_custom", width: 50, align:'center',
					itemTemplate: function(value, item) {
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customButton
						if (item.allowedRun == 1){
							$customButton = $("<img src='/img/kpofin/img/Rocket.png' alt='Run WF' class='rocketButton' title='Run WF' width='16' height='16' border='0'>")
							.click(function(e) {
								$scope.showConfirmDialog(item);
								e.stopPropagation();
							});
						} else {
							$customButton = $("<img src='/img/kpofin/img/Rocket_gray.png' alt='Run WF' class='rocketButtonGray' title='Please initiate process after approving (posting) invoice in SAP' width='16' height='16' border='0'>");
						}
						return $result.add($customButton);
					}
				}, {
					type: "control_custom", width: 50, align:'center',
					itemTemplate: function(value, item) {
						
						var $result = jsGrid.fields.control.prototype.itemTemplate.apply(this, arguments);
						var $customButton
						if ((item.InitiatorID == g_vars.currentUserID && item.WFStatus != "")) {
							$customButton = $("<img src='/img/kpofin/img/delete.png' alt='Delete WF' class='rocketButton' title='Delete WF' width='16' height='16' border='0'>")
							.click((e) => {
								$scope.modalScope.confirm("","Delete WF?","question")
								.then((ok) => {
									
									if (ok) {
										$scope.modalScope.loading("Please, wait.");
										return $scope.stopWF(item.WFID, item.InitiatorID)
										.then((res) => {
											return $scope.deleteWF(item.WFID, item.InitiatorID, item.DataID)
											.then((res) => {
												
												$("#InvTablePanelID").jsGrid("loadData");
												setTimeout(() => $scope.init());
												$scope.modalScope.close();
												e.stopPropagation();
											})
										})
										.caught((err) => $scope.modalScope.alert("Error", err.message, "error"))
									}
								})
							});
						} else {
							$customButton = $("<img src='/img/kpofin/img/delete.png' style='opacity:0.5' disabled alt='Delete WF' class='rocketButtonGray' title='A running process can only be deleted by the initiator' width='16' height='16' border='0'>");
						}
						
						return $result.add($customButton);
					}
				} ],
				controller: {
					loadData: $scope.loadInvGridData
				}
			});
		}
	};
	
	$scope.initInterval = window.setInterval(() => {
		if($scope.modalScope && $scope.modalScope.loading) {
			window.clearInterval($scope.initInterval);
			$scope = $.extend($scope, scopeBody);
			$scope.init();
		}
	}, 10);
});