
app.controller('mainCtrl', function($scope, $timeout, Model) {
	$scope.gv = gv;	
	$scope.model = new Model();
	$scope.folders = [];
	$scope.levelsEnable = false;
	$scope.currentFolderRow = {levels:[]};
	$scope.addLevel = function() {
		if($scope.currentFolderRow && $scope.currentFolderRow.rootID) {
			$scope.currentFolderRow.levels.push({
				level:$scope.currentFolderRow.levels.length + 1,
				catID:null,
				attrID:null,
				attrType:null,
				dictField:null,
				dictID:null,
				dictFields:[],
				attributes:[]
			});
		}
	};
	
	$scope.delSelectedFolder = function() {
		if($scope.currentFolderRow && $scope.currentFolderRow.rootID) {
			$scope.modalScope.confirm("",  "Delete selected folder?", "quest")
			.then(function(res){
				if (res) {
					$scope.modalScope.loading("Waiting...");
					return $scope.model.deleteFolder($scope.currentFolderRow.rootID)
					.then(function(res){
						if(res.data.ok) {
							
							var row = _.find($scope.folders, {"$$hashKey": $scope.currentFolderRow.$$hashKey});
							if(row) {
								_.remove($scope.folders, {"$$hashKey": $scope.currentFolderRow.$$hashKey});
							}
							$scope.currentFolderRow = null;
							setTimeout(function() {$scope.$apply();});
							$scope.modalScope.close();
							$scope.modalScope.alert("", "Folder deleted.", "message");
						} else {
							if(res.data.errMsg) {
								
								throw new Error(res.data.errMsg);
							}
						}
					})
				}
			})
			.caught(function(err){
				$scope.modalScope.close();
				$scope.modalScope.alert("Error",err.message, "error");
			})
		}
	};
	
	$scope.saveCurrentData = function() {
		
		var saveData = $.extend(true, {}, $scope.currentFolderRow);
		delete saveData.$$hashKey;
		delete saveData.categories;
		var i = 0, len = saveData.levels.length;
		for(i = 0; i<len; i++) {
			saveData.levels[i].rootID = saveData.rootID;
			saveData.levels[i].rootName = saveData.rootName;
			delete saveData.levels[i].$$hashKey;
			delete saveData.levels[i].attributes;
			delete saveData.levels[i].dictFields;
		}
		
		var strSaveData = JSON.stringify(saveData.levels);
		if (!saveData.ClassificationID) {
			$scope.modalScope.alert("Error", "Classification is not selected.", "error");
			return;
		}
		if (!strSaveData) {
			$scope.modalScope.alert("Error", "No Data for save.", "error");
			return;
		}
		$scope.modalScope.loading("Waiting...");
		return Promise.resolve($.ajax({
			type: "POST",
			url: gv.urlPrefix + "/api/v2/kpointegration/SaveFolderOrganize",
			data: {
				saveData: strSaveData,
				classificationID: saveData.ClassificationID
			},
			headers: {
				OTCSticket: decodeURIComponent($.cookie('LLCookie'))
			}
		}))
		.then(function(res){
			
			if(!res.results.data.ok){
				throw new Error(res.results.data.errMsg);
			} else {
				$scope.modalScope.close();
				$scope.modalScope.alert("", "Data successfully saved.", "message");
			}
		})
		.caught(function(err) {
			$scope.modalScope.close();
			$scope.modalScope.alert("Error", err.message, "error");
		})
	};
	
	$scope.swap = function(xs, i, j){
		var tempj = xs[j];
		var tempi = xs[i];
		xs[j] = xs[i];
		xs[i] = tempj;
		
		return xs;
	};
	
	$scope.rowUp = function(key) {
		var row = _.find($scope.currentFolderRow.levels, {"$$hashKey": key});
		if(row){
			var i;
			for(i = 0; i < $scope.currentFolderRow.levels.length; i++) {
				if($scope.currentFolderRow.levels[i].$$hashKey == key) {
					break
				}
			}
			var index = i;
			if(index > 0) {
				var swapIndex = index - 1;
				$scope.currentFolderRow.levels = $scope.swap($scope.currentFolderRow.levels, index, swapIndex)
				for(i = 0; i < $scope.currentFolderRow.levels.length; i++) {
					$scope.currentFolderRow.levels[i].level = i + 1;
				}
				setTimeout(function() {$scope.$apply();});
			}
		}
	};
	
	$scope.rowDown = function(key) {
		var row = _.find($scope.currentFolderRow.levels, {"$$hashKey": key});
		if(row){
			var i, len = $scope.currentFolderRow.levels.length;
			for(i = 0; i < $scope.currentFolderRow.levels.length; i++) {
				if($scope.currentFolderRow.levels[i].$$hashKey == key) {
					break
				}
			}
			var index = i;
			if(index < len) {
				var swapIndex = index + 1;
				$scope.currentFolderRow.levels = $scope.swap($scope.currentFolderRow.levels, index, swapIndex)
				for(i = 0; i < $scope.currentFolderRow.levels.length; i++) {
					$scope.currentFolderRow.levels[i].level = i + 1;
				}
				setTimeout(function() {$scope.$apply();});
			}
			
		}
	};
	
	$scope.deleteLevelRow = function(key) {
		var row = _.find($scope.currentFolderRow.levels, {"$$hashKey": key});
		if(row){
			_.remove($scope.currentFolderRow.levels, {"$$hashKey": key});
			var i;
			for(i = 0; i < $scope.currentFolderRow.levels.length; i++) {
				$scope.currentFolderRow.levels[i].level = i + 1;
			}
			setTimeout(function() {$scope.$apply();});
		}
	};
	
	$scope.getDictionaryFields = function(catId, attrId) {
		return Promise.resolve($.ajax({
			type: "POST",
			url: gv.urlPrefix,
			data: {
				"func"	:	"kpointegration.getDictionaryFilelds",
				'CatID'	:	catId,
				'AttrID':	attrId
			}
		}))
		.then(function(res) {
			if(res.OK) {
				var dictFields = res.value;
				return dictFields;
			} else {
				return []
			}
		})
	};
	
	$scope.getCategoryAttr = function(catID){
		return Promise.resolve($.ajax({
			type: "GET",
			url: gv.urlPrefix + "/api/v1/kpointegration/GetAttrsOfCategories/" + catID, 
			headers: {
				OTCSticket: decodeURIComponent($.cookie('LLCookie'))
			}
		}))
		.then(function(res){
			if(res.ok) {
				var i = 0;
				for(i = 0; i<res.data.value.length; i++){
					res.data.value[i].DisplayName = res.data.value[i].DisplayName  + '(' + res.data.value[i].Type + ')' 
				}
				return res.data;
			} else {
				throw new Error(res.errMsg);
			}
		})
		.caught(function(err) {
			throw new Error((err.message) ? err.message:err.responseJSON.error);
		})
	};
	
	$scope.changeAttribute = function(key) {
		var row = _.find($scope.currentFolderRow.levels, {"$$hashKey": key});
		if(row){
			var i = 0;
			for(i = 0; i<row.attributes.length; i++) {
				if(row.attributes[i].ID == row.attrID) {
					row.attrType = row.attributes[i].Type;
					row.dictID = (row.attributes[i].DictionaryID)?row.attributes[i].DictionaryID:0; 
					break;
				}
			}
		}
		if(row && row.attrType) {
			switch (row.attrType){
				case 600:
					return $scope.getDictionaryFields(row.catID, row.attrID)
					.then(function(res){
						row.dictFields = res;
					})
					.caught(function(err) {
						$scope.modalScope.alert("Error", err.message, "error");
					})
					.finally(function() {
						setTimeout(function() {$scope.$apply();});
					})
				break
			}
		}
	};
	
	$scope.changeCategory = function(key) {
		var row = _.find($scope.currentFolderRow.levels, {"$$hashKey": key});
		if(row){
			return $scope.getCategoryAttr(row.catID)
			.then(function(res){
				if(res.OK){
					row.attributes = res.value;
					setTimeout(function() {$scope.$apply();});
				}
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
		}
	};
	
	$scope.getFolderCategories = function(folderID){
		return Promise.resolve($.ajax({
			type: "GET",
			url: gv.urlPrefix + "/api/v1/kpointegration/GetFolderCategories/" + folderID, 
			headers: {
				OTCSticket: decodeURIComponent($.cookie('LLCookie'))
			}			
		}))
		.then(function(res){
			if(res.ok) {
				return res.data;
			} else {
				throw new Error(res.errMsg);
			}
		})
		.caught(function(err) {
			throw new Error((err.message) ? err.message:err.responseJSON.error);
		})
	};
	
	$scope.addNewRootFolder = function() {
		$scope.folders.push({
			"rootName":null, 
			"rootID":null,
			"categories" :[],
			"levels":[]
		});
	};
	
	$scope.selectFolderRow = function(key) {
		var row = _.find($scope.folders, {"$$hashKey": key});
		if(row) {
			$scope.currentFolderRow = row;
			$scope.levelsEnable = true;
			if(row.levels.length > 0){
				
				if(!!!row.rootID) {
					return true;
				};
				$scope.modalScope.loading("Waiting...");
				return $scope.getFolderCategories(row.rootID)
				.then(function(catData) {
					row.categories = catData;
					// get level attributes
					return Promise.map($scope.currentFolderRow.levels, function(level){
						if(!!!level.catID) {
							return true;
						};
						return $scope.getCategoryAttr(level.catID)
						.then(function(data){
							if(data.OK){
								level.attributes = data.value;
							}
							return true
						})
					})
					.then(function(res) {
						// get level templates
						return Promise.map($scope.currentFolderRow.levels, function(level) {
							if(!!!level.catID && !!!level.attrID) {
								return true;
							};
							return $scope.getDictionaryFields(level.catID, level.attrID)
							.then(function(data){
								level.dictFields = data;
								return true
							})
						})
						.then(function(res) {
							$scope.modalScope.close()
							return true
						})
					})
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(function() {$scope.$apply();});
				})
			}
			setTimeout(function() {$scope.$apply();});
		} else {
			$scope.currentFolderRow = null;
			$scope.levelsEnable = false;
		}
	};
	
	$scope.selectFolder = function(key){
		$scope.model.selectFolder(600, 400, $scope)
		.then(function(res) {
			if(res.value) {
				var row = _.find($scope.folders, {"$$hashKey": key});
				if(row) {
					$scope.currentFolderRow = row;
					$scope.levelsEnable = true;
					row.rootID = res.value;
					row.rootName = res.name;
					row.categories = [];
					$scope.modalScope.loading("Waiting...");
					return $scope.getFolderCategories(row.rootID)
					.then(function(catData){
						$scope.modalScope.close();
						row.categories = catData;
						row.levels=[];
					})
					.caught(function(err) {
						$scope.modalScope.alert("Error", err.message, "error");
					})
				}
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally(function() {
			setTimeout(function() {$scope.$apply();});
		})
	};
	
	$scope.init = function(){
		$("#panel-left").resizable({
			handles: "e",
			handleSelector: "#splitter-left",
			resizeHeight: false
		});
		$scope.modalScope.loading("Waiting...");
		Promise.all([ 	$scope.model.getHeadersFolderOrganize(),
						$scope.model.getAllExistClassifications()
					])
		.spread(function(folders, classifications) {
			$scope.availableClassifications = classifications;
			if(folders.ok) {
				if(folders.data.data.length > 0) {
					var e, i, tmp = {};
					for(i = 0; i<folders.data.data.length; i+=1) {
						e = folders.data.data[i];
						if(!!!tmp[ e.RootID.toString() ]) {
							tmp[ e.RootID.toString() ] = {	"ID":e.ID,
															"rootID":e.RootID, 
															"rootName":e.RootName,
															"ClassificationID":e.ClassificationID,
															"categories" :[],
															"levels":[]};
						} 
						tmp[ e.RootID.toString() ].levels.push({
							level		:e.Level,
							catID		:e.CatID,
							attrID		:e.AttrID,
							attrType	:e.AttrType,
							dictField	:e.FieldID,
							dictID		:e.DictID,
							dictFields	:[],
							attributes	:[]
						});
					}
					_.forEach(tmp, function(row){
						$scope.folders.push(row);
					})
				}
				$scope.modalScope.close();
			} else {
				throw new Error(folders.errMsg)
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally(function(){
			setTimeout(function() {$scope.$apply();});
		})
		
	};
	$timeout(function() {
		$scope.$watch('modalScope', function() {
			if($scope.modalScope) {
				$scope.init();
			}
		})
	});
});