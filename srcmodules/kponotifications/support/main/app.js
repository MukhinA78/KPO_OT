app.controller('mainCtrl', function($scope, $sce, $timeout, Model) {
	$scope.gv = gv;	
	$scope.model = new Model();
	$scope.emailTemplates = [];
	$scope.errorMessage = "";
	$scope.gridmessages = {
		warning: gv.translates.warning,
		dataChangeContinue: gv.translates.dataChangeContinue
	};
	$scope.availableConditionTypes = gv.availableConditionTypes;
	$scope.availableWFConditionTypes = gv.availableWFConditionTypes;
	$scope.availableConditions = gv.availableConditions;
	$scope.attributesSource = gv.attributesSource;
	$scope.operands = gv.operands;
	$scope.recipientTypes = gv.recipientTypes;
	$scope.selectedRuleRow = null;
	$scope.selectedConditions = [];
	$scope.selectedRecipients = [];
	$scope.selectedCc = [];
	$scope.selectedActions = [];
	$scope.availableCategories = [];
	$scope.availableAliacesTypes = gv.availableAliacesTypes;
	$scope.actionTypes = gv.actionTypes;
	
	$scope.data = $scope.model.getRulesHeader() ;
	
	$scope.trustSrc = (src) => {
		return $sce.trustAsResourceUrl(src);
	};
	$scope.addAction = () => {
		$scope.selectedActions.push({ "id":null, "type":null })
	};
	$scope.delAction = (key) => {
		var row = _.find($scope.selectedActions, { "$$hashKey": key });
		if (row) {
			_.remove($scope.selectedActions, { "$$hashKey": key });
		}
	};
	$scope.addRecipient = () => {
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				$scope.selectedRecipients.push($scope.model.getEmtyRecipientRow())
			break
			case 'cc':
				$scope.selectedCc.push($scope.model.getEmtyRecipientRow())
			break
		}
	};
	$scope.addNewRule = () => {
		return $scope.ruleScope.newRule()
		.then(data => {
			if (data) {
				return $scope.createNewRule(data)
			}
		})
		.caught(err => {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
		})
		.finally(() => {
			setTimeout(() => $scope.$apply());
		})
	};
	$scope.editExclusionList = () => {
		return $scope.exclusionScope.editExclusionList($scope.selectedRuleRow)
		.then(function(res) {
			if (res) {
				
			}
		})
	};
	$scope.editSelectedRule = () => {
		return $scope.ruleScope.editRule($scope.selectedRuleRow)
		.then(function(res) {
			if (res) {
				$scope.modalScope.close();
				return $scope.model.editRule(res) // save to DB
				.then(function(data) {
					
					$scope.modalScope.alert("", $scope.gv.translates.ruleEditSuccessfully, "message");
					$scope.selectedRuleRow.name = res.name;
					$scope.selectedRuleRow.description = res.description;
					$scope.selectedRuleRow.fullname	=	res.id + '. '+ res.name;
					$scope.selectedRuleRow.singleSend = res.singleSend;
					$scope.selectedRuleRow.isActive = res.isActive;
					$scope.selectedRuleRow.isUnsubscrible = res.isUnsubscrible;
					$scope.selectedRuleRow.EnableSend = res.EnableSend;
					
					$scope.selectedRuleRow.messageSend = res.messageTemplate;
					$scope.selectedRuleRow.unsubscribleTemplate = res.unsubscribleTemplate;
					$scope.selectedRuleRow.fieldFrom = res.fieldFrom;
					$scope.selectedRuleRow.isRecipientsNull = res.isRecipientsNull;
					$scope.selectedRuleRow.aliaces = res.aliaces;
					$scope.selectedRuleRow.DayMask = res.DayMask;
					$scope.selectedRuleRow.HourMask = res.HourMask;
					$scope.selectedRuleRow.MinuteMask = res.MinuteMask;
					return true; 
				})
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error")
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	
	$scope.checkSQL = () =>{ 
		$scope.modalScope.loading($scope.gv.translates.waiting);
		return $scope.model.getSearchingSQL($scope.selectedRuleRow['id'], $scope.selectedRuleRow['type'])
		.then(function(res) {
			if (res.ok) {
				$scope.modalScope.alert("SQL", res.sqlData, "message");
			} else {
				throw new Error(res.errMsg);
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	$scope.showDetailedLog = () =>{
		return $scope.detailedLogScope.show()
		.then(function(res) {
			if (res) {
					
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	$scope.editAttrsMap = () => {
		return $scope.attrsScope.show()
		.then(function(res) {
			if (res) {
				$scope.aliaces = res.data
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error")
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	$scope.delSelectedRule = () =>{
		$scope.modalScope.confirm($scope.gv.translates.warningXLATEMsg, $scope.gv.translates.deleteTemplateSelectedRule, "quest")
		.then(function(res) {
			if (res) {
				return $scope.model.delSelectedRule($scope.selectedRuleRow['id'])
				.then(function(res) {
					if (res.ok) {
						_.remove($scope.data.rulesHeadersData, { "$$hashKey": $scope.selectedRuleRow['$$hashKey'] });
						return null;
					} else {
						throw new Error(res.errMsg);
					}	
				})
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	
	$scope.selectRule = function(data, hard) {
		if (data && (!$scope.selectedRuleRow || ($scope.selectedRuleRow.id != data.id) || hard)) {
			$scope.selectedRuleRow = data;
			$scope.roleSelected = true;
			$scope.model.saveEnabled = true;
			$scope.modalScope.loading($scope.gv.translates.waiting);
			return Promise.all([$scope.model.getConditionsForRule(data.id, data.type, data.mapID, $scope),
								$scope.model.getRecipientsForRule(data.id, $scope),
								$scope.model.getCcForRule(data.id, $scope),
								$scope.model.getActionsForRule(data.id, $scope)])
			.spread(function(resConditions, resRecipients, cc, actions) {
				if (resConditions.availableSteps) {
					$scope.availableWFSteps = resConditions.availableSteps;
				} else {
					$scope.availableWFSteps = [];
				}
				if (resConditions.availableWFAttributes) {
					$scope.availableWFAttributes = resConditions.availableWFAttributes;
				} else {
					$scope.availableWFAttributes = [];
				}
				$scope.selectedConditions = resConditions.conditions;
				$scope.selectedRecipients = resRecipients;
				$scope.selectedCc = cc;
				$scope.selectedActions = actions;
				$scope.modalScope.close();
				return true
			})
			.caught(function(err) {
				$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
			})
			.finally(function() {
				setTimeout(() => $scope.$apply());
			})
		}
	};
	
	$scope.createNewRule = function(data) {
		return $scope.model.createNewRule(data)
		.then(function(res) {
			var item = res[0];
			$scope.data['rulesHeadersData'].push({	"name"	:	item.Name,
					"fullname"			:	item.ID + '. ' + item.Name,
					"type"				:	item.type,
					"mapID"				:	item.mapID,
					"id"				:	item.ID,
					"description"		:	item.Description, 
					"singleSend"		:	item.SingleSend,
					"isActive"			:	item.isActive,
					"isUnsubscrible"	:	item.IsUnsubscribe,
					"EnableSend"		:	item.EnableSend,
					"messageSend"		:	item.MessageTemplateID,
					"unsubscribleTemplate"	:	item.UsubscribeTemplateID,
					"fieldFrom"			:	item.From,
					"isRecipientsNull"	:	item.isRecipientsNull,
					"RecipientsOrCc"	:	"recipients",
					"aliaces"			:	item.Aliaces,
					"DayMask"			:	item.DayMask,
					"HourMask"			:	item.HourMask,
					"MinuteMask"		:	item.MinuteMask
				});
				
			setTimeout(() => $scope.$apply());
		})
		.caught(function(err) {
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error")
		})
	};
	
	$scope.addGroupConditions = () => {
		
		var c = $scope.model.getEmptyConditionRow(1, $scope.selectedRuleRow.type, $scope.selectedRuleRow.mapID);
		c.orderNum = $scope.selectedConditions.length + 1;
		$scope.selectedConditions.push(c);
	};
	
	$scope.addCondition = function(key) {
		var c = $scope.model.getEmptyConditionRow(0, $scope.selectedRuleRow.type, $scope.selectedRuleRow.mapID);
		if (!key) {
			c.orderNum = $scope.selectedConditions.length + 1;
			$scope.selectedConditions.push(c);
		} else {
			var row = _.find($scope.selectedConditions, { "$$hashKey": key });
			if (row) {
				c.orderNum = row.groupData.length + 1;
				row.groupData.push(c);
			}
		}
	};
	
	$scope.deleteGroupConditionRow = function(key) {
		var row = _.find($scope.selectedConditions, { "$$hashKey": key });
		if (row) {
			$scope.modalScope.confirm("Message", $scope.gv.translates.del, "quest")
			.then(function(res) {
				if (res){
					if (row.id) {
						$scope.modalScope.loading($scope.gv.translates.waiting);
						return $scope.model.deleteConditionGroupRow($scope.selectedRuleRow.id, $scope.selectedRuleRow.type, row.orderNum)
						.then(function(res) {
							setTimeout(() => $scope.$apply());
							return $scope.selectRule($scope.selectedRuleRow, true);
						})
					} else {
						_.remove($scope.selectedConditions, { "$$hashKey": key });
						setTimeout(() => $scope.$apply());
					}
				}
			})
		}
	};
	
	$scope.swap = function(xs, i, j){
		try {
			var tempj = xs[j];
			var tempi = xs[i];
			xs[j] = xs[i];
			xs[i] = tempj;
			//
			var iOrderNum = new Number(xs[j].orderNum).valueOf();
			var jOrderNum = new Number(xs[i].orderNum).valueOf();
			
			var iOperand = new String(xs[j].operand).valueOf();
			var jOperand = new String(xs[i].operand).valueOf();
			
			xs[j].orderNum = jOrderNum;
			xs[i].orderNum = iOrderNum;
			
			if ((i == 0 && j == 1) || (i == 1 && j == 0)) {
				xs[j].operand = jOperand.toString();
				xs[i].operand = iOperand.toString(); 
			} else {
			
			}
			return xs;
		} catch(err) {
			
			throw new Error(err.message);
		}
	};
	
	$scope.moveUp = function(key, gr) {
		var row;
		var lenCon;
		if (gr) {
			group =_.find($scope.selectedConditions, { "$$hashKey": gr.$$hashKey });
			if (group) {
				row = _.find(group.groupData, { "$$hashKey": key });
				lenCon = group.groupData.length;
			}
		} else {
			lenCon = $scope.selectedConditions.length;
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		}
		if (row) {
			var index, swapIndex;
			if (!gr){
				index = row.orderNum - 1;
				if (index > 0) {
					swapIndex = index - 1;
					$scope.selectedConditions = $scope.swap($scope.selectedConditions, index, swapIndex)
					setTimeout(() => $scope.$apply());
				}
			} else {
				index = row.orderNum - 1;
				if (index > 0) {
					swapIndex = index - 1;
					group.groupData = $scope.swap(group.groupData, index, swapIndex)
					setTimeout(() => $scope.$apply());
				}
			}
		}
	};
	
	$scope.moveDown = function(key, gr) {
		var row, group;
		var lenCon;
		if (gr) {
			group =_.find($scope.selectedConditions, { "$$hashKey": gr.$$hashKey });
			if (group) {
				row = _.find(group.groupData, { "$$hashKey": key });
				lenCon = group.groupData.length;
			}
		} else {
			lenCon = $scope.selectedConditions.length;
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		}
		if (row) {
			var index, swapIndex;
			if (!gr){
				index = row.orderNum - 1;
				if (row.orderNum < lenCon) {
					swapIndex = index + 1;
					$scope.selectedConditions = $scope.swap($scope.selectedConditions, index, swapIndex);
					setTimeout(() => $scope.$apply());
				}
			} else {
				index = row.orderNum - 1;
				if (row.orderNum < lenCon) {
					swapIndex = index + 1;
					group.groupData = $scope.swap(group.groupData, index, swapIndex);
					setTimeout(() => $scope.$apply());
				}
			}
		}
	};
	
	$scope.deleteConditionRow = function(key, gr) {
		var row;
		if (gr) {
			row = _.find($scope.selectedConditions, { "$$hashKey": gr.$$hashKey });
		} else {
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		}
		if (row) {
			var conditionId = row.id;
			if (conditionId) {
				$scope.modalScope.confirm("Message", $scope.gv.translates.del, "quest")
				.then(function(res) {
					if (res){
						var i;
						if (!gr) {
							_.remove($scope.selectedConditions, { "$$hashKey": key });
							// rebuild orderNum
							for(i=0; i<$scope.selectedConditions.length; i++){
								$scope.selectedConditions[i].orderNum = i+1
							}
						} else {
							var groupRow = _.find(row.groupData, { "$$hashKey": key });
							if (groupRow) {
								_.remove(row.groupData, { "$$hashKey": key });
								// rebuild orderNum 
								for(i=0; i<row.groupData.length; i++){
									row.groupData[i].orderNum = i+1
								}
							}
						}
						$scope.modalScope.loading($scope.gv.translates.waiting);
						return $scope.model.deleteConditionRow($scope.selectedRuleRow.id, $scope.selectedRuleRow.type, conditionId)
						.then(function(res) {
							$scope.modalScope.close();
							return true;
						})
					}
					setTimeout(function(){ $scope.$apply(); });
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
			} else {
				if (!gr) {
					_.remove($scope.selectedConditions, { "$$hashKey": key });
					// rebuild orderNum
					for(i=0; i<$scope.selectedConditions.length; i++){
						$scope.selectedConditions[i].orderNum = i+1
					}
				} else {
					var groupRow = _.find(row.groupData, { "$$hashKey": key });
					if (groupRow) {
						_.remove(row.groupData, { "$$hashKey": key });
						// rebuild orderNum 
						for(i=0; i<row.groupData.length; i++){
							row.groupData[i].orderNum = i+1
						}
					}
				}
				setTimeout(function(){ $scope.$apply(); });
			}
		}
	};
	
	$scope.wfTypeChange = function(key, gr) {
		var row 
		if (gr) {
			row = _.find($scope.selectedConditions, { "$$hashKey": gr.$$hashKey });
		} else {
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		}
		
		if (row) {
			if (!gr) {
				switch (row.type) {
					case 'attribute':
						row.conditionAndValueHide = false;
						row.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/wfattribute.html";
					break;
					case 'SQL':
						row.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/wfsql.html";
					break;
				}
			} else {
				var groupRow = _.find(row.groupData, { "$$hashKey": key });
				if (groupRow) {
					switch (groupRow.type) {
						case 'attribute':
							groupRow.conditionAndValueHide = false;
							groupRow.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_wfattribute.html";
						break;
						case 'SQL':
							groupRow.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_wfsql.html";
						break;
					}
				}
			}
		}
	};
	
	$scope.typeChange = function(key, gr) {
		var row 
		if (gr) {
			row = _.find($scope.selectedConditions, { "$$hashKey": gr.$$hashKey });
		} else {
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		}
		
		if (row) {
			if (!gr) {
				row.conditionAndValueHide = true;
				row.catID = null;
				row.attrID = null;
				row.attrType = null;
				row.attrSource = null;
				row.dictID = null;
				row.dictField = null;
				row.typeAttributes = [];
				row.dictFields = [];
				row.parentID = null;
				row.parentName = null;
				row.subtype = null;
				row.classificationID = null;
				row.condition = null;
				row.checkValue = null;
				
				switch (row.type) {
					case 'parent':
						row.includedTypeTemplate = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/parent.html";
					break;
					case 'attribute':
						row.conditionAndValueHide = false;
						row.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/attribute.html";
					break;
					case 'classification':
						row.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/classification.html";
					break;
					case 'objectType':
						row.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/subtype.html";
					break;
					case 'SQL':
						row.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/sql.html";
					break;
				}
			} else {
				var groupRow = _.find(row.groupData, { "$$hashKey": key });
				if (groupRow) {
					groupRow.conditionAndValueHide = true;
					groupRow.catID = null;
					groupRow.attrID = null;
					groupRow.attrType = null;
					groupRow.attrSource = null;
					groupRow.dictID = null;
					groupRow.sql = null;
					groupRow.dictField = null;
					groupRow.typeAttributes = [];
					groupRow.dictFields = [];
					groupRow.parentID = null;
					groupRow.parentName = null;
					groupRow.subtype = null;
					groupRow.classificationID = null;
					groupRow.condition = null;
					groupRow.checkValue = null;
					switch (groupRow.type) {
						case 'parent':
							groupRow.includedTypeTemplate = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_parent.html";
						break;
						case 'attribute':
							groupRow.conditionAndValueHide	= false;
							groupRow.includedTypeTemplate	= $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_attribute.html";
						break;
						case 'classification':
							groupRow.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_classification.html";
						break;
						case 'objectType':
							groupRow.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_subtype.html";
						break;
						case 'SQL':
							groupRow.includedTypeTemplate  = $scope.gv.imgPrefix + "kponotifications/main/roletypestemplates/g_sql.html";
						break;
					}
				}
			}
		}
		setTimeout(() => $scope.$apply());
	};
	$scope.checkSyntaxValue = function(val) {
		if (!val || val[0] !='{' || val[val.length-1]!='}') {
			$scope.modalScope.alert("Warning.", "The value must follow a special format. See the help for more information.", "warning")
		}
	};
	
	$scope.valueSintaxHelp = () => { 
		$scope.modalScopeHtml.alert($scope.gv.translates.valueSyntaxHelp,
				$sce.trustAsHtml("<div style='text-align:left'><b style='color:blue;'>{A:(Object,Parent,Owner):Aliace}</b> - </br> attribute aliace, where (Object,Parent,Owner) is aliace source for example {A:Parent:AliaceName},</br>"+
				"<b style='color:blue;'>{S:xxx}</b> - string, </br>" + 
				"<b style='color:blue;'>{D:(Now/TASKREADY/2019-08-20):(+-)(Y M D)}</b></br>" +
				"	for example {D:2019-08-20:+3Y:-2M:+2D} - specified date + 3 years - 2 month + 2 days, </br>"+
				"	Difference of date can been writen as: DATEDIFF(day,{D:Now:-1D},{D:Now:+5D})</br>" +
				"<b style='color:blue;'>{I:123456}</b> - integer,</br> <b style='color:blue;'>{R:1234.78}</b> - real. </b></br></br>" +
				"Mathematical expressions (+, -, *) and digital constants are also available. </br> " +
				"<b style='color:red;'>In the alias, you cannot specify the dictionary type attribute.</b></div>", "message"));
	};
	
	$scope.changeCategoryOfType = function(key, c) {
		var row;
		
		if (!c) {
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		} else {
			row = _.find(c.groupData, { "$$hashKey": key });
		};
		if (row) {
			$scope.modalScope.loading($scope.gv.translates.waiting);
			return $scope.model.getAttrsOfCategories(row.catID) 
			.then(function(res) {
				row.typeAttributes = res.value;
				$scope.modalScope.close();
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally(function() {
				setTimeout(() => $scope.$apply());
			})
		}
	};
	
	$scope.changeWFAttributeOfType = function(key, c) {
		var attrType,row;
		if (!c) {
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		} else {
			row = _.find(c.groupData, { "$$hashKey": key });
		};
		if (row) {
			var attr = _.find($scope.availableWFAttributes, { "ID": row.attrID });
			if (attr) {
				attrType = attr.Type;
				row.attrType = attrType;
			}
		}
		row.dictID = null;
		switch (attrType) {
			case 600: //Dictionary
				row.dictID = attr.DictionaryID;
				$scope.modalScope.loading($scope.gv.translates.waiting);
				return $scope.model.getDictionaryFields(row.dictID)
				.then(function(res) {
					row.dictFields = res.value;
					$scope.modalScope.close();
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(() => $scope.$apply());
				})
			break;
		}
		setTimeout(() => $scope.$apply());
	};
	
	$scope.changeAttributeOfType = function(key, c) {
		var attrType,row;
		if (!c) {
			row = _.find($scope.selectedConditions, { "$$hashKey": key });
		} else {
			row = _.find(c.groupData, { "$$hashKey": key });
		};
		if (row) {
			var attr = _.find(row.typeAttributes, { "ID": row.attrID });
			if (attr) {
				attrType = attr.Type;
				row.attrType = attrType;
			}
		}
		row.dictID = null;
		switch (attrType) {
			case 600: //Dictionary
				row.dictID = attr.DictionaryID;
				$scope.modalScope.loading($scope.gv.translates.waiting);
				return $scope.model.getDictionaryFields(row.dictID)
				.then(function(res) {
					row.dictFields = res.value;
					$scope.modalScope.close();
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(() => $scope.$apply());
				})
			break;
		}
		setTimeout(() => $scope.$apply());
	};
	
	$scope.selectRecipientUG = function(key, type){
		$scope.model.selectUser(600, 400, $scope, type)
		.then(function(res){
			var row;
			switch ($scope.selectedRuleRow.RecipientsOrCc){
				case 'recipients':
					row = _.find($scope.selectedRecipients, { "$$hashKey": key });
				break
				case 'cc':
					row = _.find($scope.selectedCc, { "$$hashKey": key });
				break
			};
			if (row) {
				if (type == 1){
					row.UserID = res.value;
				}
				if (type == 0){
					row.GroupID = res.value;
				}
				row.UGName = res.name;
				row.CatID = null;
				row.AttrID = null;
				row.AttrSource = null;
				row.eMail = "";
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	
	$scope.changeRecipientEmail = function(key){
		var row;
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				row = _.find($scope.selectedRecipients, { "$$hashKey": key });
			break
			case 'cc':
				row = _.find($scope.selectedCc, { "$$hashKey": key });
			break
		};
		if (row) {
			row.UGName = "";
			row.CatID = null;
			row.AttrID = null;
			row.AttrSource = null;
		}
	};
	
	$scope.changeRecipientCategory = function(key){
		var row;
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				row = _.find($scope.selectedRecipients, { "$$hashKey": key });
			break
			case 'cc':
				row = _.find($scope.selectedCc, { "$$hashKey": key });
			break
		};
		if (row) {
			$scope.modalScope.loading($scope.gv.translates.waiting);
			return $scope.model.getAttrsOfCategories(row.CatID) 
			.then(function(res) {
				row.attributes = res.value;
				$scope.modalScope.close();
			})
			.caught(function(err) {
				$scope.modalScope.alert("Error", err.message, "error");
			})
			.finally(function() {
				row.UGName = "";
				row.UserID = null;
				row.GroupID = null;
				row.eMail = "";
				setTimeout(() => $scope.$apply());
			})
		}
	};
	
	$scope.changeRecipientAttribute = function(key){
		var row;
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				row = _.find($scope.selectedRecipients, { "$$hashKey": key });
			break
			case 'cc':
				row = _.find($scope.selectedCc, { "$$hashKey": key });
			break
		};
		if (row) {
			row.UGName = "";
			row.UserID = null;
			row.GroupID = null;
			row.eMail = "";
		}
	};
	$scope.changeRecipientWFAttribute = function(key){
		var row;
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				row = _.find($scope.selectedRecipients, { "$$hashKey": key });
			break
			case 'cc':
				row = _.find($scope.selectedCc, { "$$hashKey": key });
			break
		};
		if (row) {
			row.UGName = "";
			row.UserID = null;
			row.GroupID = null;
			row.eMail = "";
		}
	};
	
	$scope.recipientTypeChange = function(key){
		var row;
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				row = _.find($scope.selectedRecipients, { "$$hashKey": key });
			break
			case 'cc':
				row = _.find($scope.selectedCc, { "$$hashKey": key });
			break
		};
		if (row) {
			row.UGName = "";
			row.UserID = null;
    		row.GroupID = null;
    		row.eMail = "";
			row.CatID = null;
			row.AttrID = null;
			row.AttrSource = null;
		}
	};
	$scope.delRecipient = function (key) {
		
		function deleteRecipientOrCc(ruleId, rowId, type){
			switch (type){
				case 'recipients':
					 return $scope.model.deleteRecipient(ruleId, rowId)
				break
				case 'cc':
					 return $scope.model.deleteCc(ruleId, rowId);
				break
			};
		}
		var row;
		
		switch ($scope.selectedRuleRow.RecipientsOrCc){
			case 'recipients':
				row = _.find($scope.selectedRecipients, { "$$hashKey": key });
			break
			case 'cc':
				row = _.find($scope.selectedCc, { "$$hashKey": key });
			break
		};
		if (row) {
			if (row.ID) {
				$scope.modalScope.loading($scope.gv.translates.waiting);
				return deleteRecipientOrCc($scope.selectedRuleRow.id, row.ID, $scope.selectedRuleRow.RecipientsOrCc)
				//return $scope.model.deleteRecipient($scope.selectedRuleRow.id, row.ID)
				.then(function(res){
					
					switch ($scope.selectedRuleRow.RecipientsOrCc){
						case 'recipients':
							_.remove($scope.selectedRecipients, { "$$hashKey": key });
						break
						case 'cc':
							_.remove($scope.selectedCc, { "$$hashKey": key });
						break
					};
					
					$scope.modalScope.close();
					setTimeout(() => $scope.$apply());
				})
				.caught(function(err) {
					$scope.modalScope.alert("Error", err.message, "error");
				})
				.finally(function() {
					setTimeout(() => $scope.$apply());
				})
			} else {
				switch ($scope.selectedRuleRow.RecipientsOrCc){
					case 'recipients':
						_.remove($scope.selectedRecipients, { "$$hashKey": key });
					break
					case 'cc':
						_.remove($scope.selectedCc, { "$$hashKey": key });
					break
				};	
				setTimeout(() => $scope.$apply());
			}
		}
	};
	$scope.selectFolder = function(key, c){
		$scope.model.selectFolder(600, 400, $scope)
		.then(function(res){
			var row;
			if (!c) {
				row = _.find($scope.selectedConditions, { "$$hashKey": key });
			} else {
				row = _.find(c.groupData, { "$$hashKey": key });
			};
			if (row) {
				row.parentID = res.value;
				row.parentName = res.name;
			}
		})
		.caught(function(err) {
			$scope.modalScope.alert("Error", err.message, "error");
		})
		.finally(function() {
			setTimeout(() => $scope.$apply());
		})
	};
	
	$scope.saveCurrentSettings = () => {
		var savedConditionsData = {
			"ruleID":$scope.selectedRuleRow.id,
			"conditions":[]
		};
		var savedRecipientsData = {
			"ruleID":$scope.selectedRuleRow.id,
			"recipients":[],
			"cc":[]
		};
		var savedActionsData = {
			"ruleID":$scope.selectedRuleRow.id,
			"actions":[]
		};
		$scope.modalScope.loading($scope.gv.translates.waiting);
		return  Promise.all([	/*$scope.model.deleteConditionRows($scope.selectedRuleRow.id, $scope.selectedRuleRow.type)*/
								,$scope.model.deleteRecipientRows($scope.selectedRuleRow.id)
								,$scope.model.deleteCcRows($scope.selectedRuleRow.id)
								//,$scope.model.deleteActionRows($scope.selectedRuleRow.id)
							])
		.spread(function(	//resDeleteCondition
							resDeleteRecipient
							,resDeleteCc
							//,resDeleteAction 
						) {
			_.forEach($scope.selectedRecipients, item => {
				if (item.Type) {
					savedRecipientsData.recipients.push({
						Type:item.Type,
						UserID:(item.UserID) ? item.UserID : 0,
						GroupID:(item.GroupID) ? item.GroupID : 0,
						UGName:item.UGName,	   
						AttrSource:(item.AttrSource)?item.AttrSource:0,
						CatID:(item.CatID)?item.CatID:0,
						MapID:($scope.selectedRuleRow.mapID) ? $scope.selectedRuleRow.mapID : 0,
						StepID:(item.StepID)?item.StepID:0,
						AttrID:(item.AttrID)?item.AttrID:0,
						ServiceID:(item.ServiceID)?item.ServiceID:0,
						eMail:item.eMail
					});
				}
			});
			_.forEach($scope.selectedCc, item => {
				if (item.Type) {
					savedRecipientsData.cc.push({
						Type:item.Type,
						UserID:(item.UserID) ? item.UserID : 0,
						GroupID:(item.GroupID) ? item.GroupID : 0,
						UGName:item.UGName,	   
						AttrSource:(item.AttrSource)?item.AttrSource:0,
						CatID:(item.CatID)?item.CatID:0,
						MapID:($scope.selectedRuleRow.mapID) ? $scope.selectedRuleRow.mapID : 0,
						StepID:(item.StepID)?item.StepID:0,
						AttrID:(item.AttrID)?item.AttrID:0,
						ServiceID:(item.ServiceID)?item.ServiceID:0,
						eMail:item.eMail
					});
				}
			});
			_.forEach($scope.selectedActions, (item) => {
				if (item.ID) {
					var act = _.find(savedActionsData.actions, { "id": item.ID, "type":item.type  });
					if (!act && item.ID && item.type) {
						savedActionsData.actions.push({id:item.ID, type:item.type});
					}
				}
			});
			_.forEach($scope.selectedConditions, function(item) {
				var condition = {
					"id": item.id,
					"type":item.type,
					"isGroup":item.isGroup,
					"condition":item.condition,
					"operand":item.operand,
					"groupOperand":(item.isGroup)?item.operand:'',
					"orderNum":(item.orderNum)?item.orderNum:0,
					"groupOrderNum":0,
					"stepID":(item.stepID)?item.stepID:null,
					"catID":(item.catID)?item.catID:0,
					"attrID":(item.attrID)?item.attrID:0,
					"attrType":(item.attrType)?item.attrType:0,
					"attrSource":item.attrSource,
					"subtype":(item.subtype)?item.subtype:0,
					"dictID":(item.dictID)?item.dictID:0,
					"dictField":(item.dictField)?item.dictField:0,
					"parentID":(item.parentID)?item.parentID:0,
					"parentName":item.parentName,
					"classificationID":(item.classificationID)?item.classificationID:0,
					"checkValue":item.checkValue,
					"fromSql":item.sql
				};
				if (item.isGroup == 0) {
					savedConditionsData.conditions.push(condition);
				} else {
					if (item.groupData.length > 0) {
						
						_.forEach(item.groupData, function(gitem) {
							var gcondition = {
								"id": gitem.id,
								"type":gitem.type,
								"isGroup":item.isGroup,
								"condition":gitem.condition,
								"operand":gitem.operand,
								"groupOperand":(item.isGroup)?item.operand:'',
								"orderNum":(item.orderNum)?item.orderNum:0,
								"groupOrderNum":(gitem.orderNum)?gitem.orderNum:0,
								"stepID":(item.stepID)?item.stepID:null,
								"catID":(gitem.catID)?gitem.catID:0,
								"attrID":(gitem.attrID)?gitem.attrID:0,
								"attrType":(gitem.attrType)?gitem.attrType:0,
								"attrSource":gitem.attrSource,
								"subtype":(gitem.subtype)?gitem.subtype:0,
								"dictID":(gitem.dictID)?gitem.dictID:0,
								"dictField":(gitem.dictField)?gitem.dictField:0,
								"parentID":(gitem.parentID)?gitem.parentID:0,
								"parentName":gitem.parentName,
								"classificationID":(gitem.classificationID)?gitem.classificationID:0,
								"checkValue":gitem.checkValue,
								"fromSql":gitem.sql
							};
							savedConditionsData.conditions.push(gcondition);
						})
					}
				}
			});
			
			return Promise.all([
				(	$scope.selectedRuleRow.type == 1 ||
					$scope.selectedRuleRow.type == 4 
				) ? $scope.model.saveConditionsData(savedConditionsData, $scope.model.saveConditionRow) 
				:
				($scope.selectedRuleRow.type == 5 
				) ? $scope.model.saveSQLCondition($scope.selectedRuleRow.id, $scope.selectedRuleRow.SQLQuery)
				:
				$scope.model.saveConditionsData(savedConditionsData, $scope.model.saveWFConditionRow),
				
				$scope.model.savedRecipientsData(savedRecipientsData, $scope.model.savedRecipientRow, $scope.model.savedCcRow),
				$scope.model.saveActionsData(savedActionsData)
			])
			.spread(function(resCondition, resRecipient, resActions) {
				$scope.modalScope.alert("", $scope.gv.translates.successfullySaved, "message")
				.then(function(){
					$scope.selectRule($scope.selectedRuleRow, true);
				})
			})
			.caught(err => {
				
				$scope.isError = true;
				$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
			})
		})
	};
	$scope.refresh = () => {
		$scope.selectRule($scope.selectedRuleRow, true);
	};
	$scope.readBufferScheduler = () => {
		$scope.schedulerScope.show($scope.gv.translates.readBufferScheduler, $scope.model.agents.sendAgentID, "KPONotifySendAgent", $scope.model);
	};
	$scope.writeBufferScheduler = () => {
		$scope.schedulerScope.show($scope.gv.translates.writeBufferScheduler, $scope.model.agents.writeAgentID, "KPONotifyWriteAgent", $scope.model);
	};
	$scope.init = () => {
		
		$scope.modalScope.loading($scope.gv.translates.waiting);
		var selectorV = $("#splitter-center");
		jQ("#panel-left").resizable({
			handles: "e",
			handleSelector: selectorV,
			resizeHeight: false,
			resizeWidth:true,
			aspectRatio: true
		});
		var selectorH = $("#splitter-horizontal");
		jQ("#panel-top").resizable({
			handles: "e",
			handleSelector: selectorH,
			resizeHeight: true,
			resizeWidth:false,
			aspectRatio: true
		});
		var selectorH_2 = $("#splitter-horizontal-2");
		jQ("#panel-bottom").resizable({
			handles: "e",
			handleSelector: selectorH_2,
			resizeHeight: true,
			resizeWidth:false,
			aspectRatio: true
		});
		Promise.all([
				$scope.model.allEMailTemplates(),
				$scope.model.getAllExistCategories(),
				$scope.model.getAllExistClassifications(),
				$scope.model.getAllObjectTypes(),
				$scope.model.getServicesHeaders(),
				$scope.model.getActionsHeaders(),
				$scope.model.getAllAliaces(),
				$scope.model.getAvailableAliacesServices()
				])
		.spread((etemplates, categories, sclassifications, subtypes, sevices, actions, aliaces, availableAliacesServices) => {
			$scope.emailTemplates = etemplates;
			$scope.availableCategories = categories;
			$scope.availableAliacesServices = availableAliacesServices;
			$scope.availableClassifications = sclassifications;
			$scope.availableObjectTypes = subtypes;
			$scope.sevices = sevices;
			$scope.aliaces = aliaces;
			$scope.actions = actions;
			return $scope.model.getAllHeaderRules()
			.then(function(gData) {
				_.forEach(gData, data => {
					_.forEach(data, item => {
						var template = _.find($scope.data['rulesHeadersData'], { "id": item.ID  });
						if (!template){
							var ap = JSON.stringify(item.additionalParameters);
							$scope.data['rulesHeadersData'].push({	
								"name"				:	item.Name,
								"fullname"			:	item.ID + '. ' + item.Name,
								"type"				:	item.type,
								"mapID"				:	item.mapID,
								"id"				:	item.ID,
								"description"		:	item.Description,
								"singleSend"		:	item.SingleSend,
								"isActive"			:	item.IsActive,
								"isUnsubscrible"	:	item.IsUnsubscribe,
								"EnableSend"		:	item.EnableSend,
								"messageSend"		:	item.MessageTemplateID,
								"unsubscribleTemplate"	:	item.UsubscribeTemplateID,
								"fieldFrom"			:	item.From,
								"isRecipientsNull"	:	item.isRecipientsNull,
								"RecipientsOrCc"	:	"recipients",
								"aliaces"			:	item.Aliaces,
								"repeatInterval"	:	(item.repeatInterval) ? item.repeatInterval : 1,
								"DayMask"			:	(item.DayMask) ? item.DayMask : 127,
								"HourMask"			:	(item.HourMask) ? item.HourMask : 164352,
								"MinuteMask"		:	(item.MinuteMask) ? item.MinuteMask : 1,
								"additionalParameters":	(ap && ap != 'null') ? ap : "",
								"SQLQuery"			:	item.SQLQuery
							});
						}
					});
				});
				return null
			})
		})
		.caught(err => {
			$scope.isError = true;
			$scope.modalScope.alert($scope.gv.translates.errorXLATEMsg, err.message, "error");
		})
		.finally(() => {
			if (!$scope.isError) {
				
				$scope.modalScope.close();
			}
			setTimeout(() => $scope.$apply());
			$scope.isError = false;
		})
	};	
	$timeout(() => {
		$scope.$watch('modalScope', function() {
			if ($scope.modalScope) {
				$scope.init();
			}
		})
	});
});