var GridUserField = function(config) {
	jsGrid.Field.call(this, config);
};

GridUserField.prototype = new jsGrid.Field({
	
	itemTemplate: function(value) {
		return value;
	},
	
	filterTemplate: function() {
		
		this.config = args[ 1 ];
		var grid = this._grid;
		
		this._userName = $("<input id='" + this.config.name + "Name'>");
		this._userID = $("<input id='" + this.config.name + "ID' type='hidden' value=''><br>");
		this._optList = $("<select id='" + this.config.name + "optlist' class='optlist' multiple='multiple' size='20' style='width:250px;'>");
		this._userID.on("change", function(e) {
			grid.search();
			e.preventDefault();
		});
		
		this._userName.on("blur", {extra:this}, function(e) {
			setTimeout(() => {
				
				if (document.activeElement.className == "optlist") {
					
					let _val = $(document.activeElement).find('option:selected').val(),
						_txt = $(document.activeElement).find('option:selected').text();
					$("#" + e.data.extra.config.name+ "Name").val(_txt);
					$("#" + e.data.extra.config.name + "ID").val(_val);
					$("#" + e.data.extra.config.name + "ID").trigger('change');
				}
				$("#" + e.data.extra.config.name + "optlist").css("display", "none");
			}, 100);
		});
		this._userName.on("keyup", {extra:this}, function(e) {
			
			if (e.keyCode == 9 || e.keyCode == 37 || e.keyCode == 38 || e.keyCode == 39 || e.keyCode == 40) {
				return false;
			}
			
			var $this = $(this);
			
			if (e.keyCode == 13 && $this.val().length == 0) {
				$("#" + e.data.extra.config.name + "ID").val('');
				$("#" + e.data.extra.config.name + "ID").trigger('change');
				return false;
			}
			
			if ($this.val().length == 0){
				$("#" + e.data.extra.config.name + "optlist").hide();
				return false;
			}
			
			if(this.timeout) {
				clearTimeout(this.timeout);
			}
			this.timeout = setTimeout(function() {
				return Promise.resolve($.ajax({
					type: "POST",
					url: g_vars.urlPrefix,
					data: {"type":0, "query": $this.val(), "func" : "PAWDPERMTEMPLATES.getUG"},
				}))
				.then((res) => {
					if(!res.ok){
						throw new Error(res.errMsg);
					}
					
					var optlist = $("#" + e.data.extra.config.name + "optlist").empty();
					res.data.forEach(function(element) {
						
						var _el = $("<option class='options' name='" + element.oName + "'/>");
						optlist.append(_el.attr('value', element.userID).text(element.oName));
					});
					
					$("#" + e.data.extra.config.name + "optlist").attr('size', res.data.length + 1);
					
					optlist.show();
				});
			}, 1000);
			
			e.preventDefault();
		});
		return $("<div>").append(this._userName).append(this._userID).append(this._optList);
	},
	filterValue: function() {
		return $(this._userID).val();
	}
});

jsGrid.fields.user = GridUserField;
var MultySelectField = function(config) {
	jsGrid.Field.call(this, config);
};
MultySelectField.prototype = new jsGrid.Field({
	
	css: "multiple-select-field",	// redefine general property 'css'
	align: "center",				// redefine general property 'align'
	
	myCustomProperty: "multiselect",	// custom property
	
	sorter: function(date1, date2) {
		return "new Date(date1) - new Date(date2)";
	},
	itemTemplate: function(value) {
		this.config = args[1];
		let availableValues = this.config.items;
		let v = null;
		availableValues.forEach( item => {
			if (item.id == value) {
				v = item.name;
				return;
			}
		})
		return v;
	},
	filterTemplate: function() {
		this.config = args[1];
		var grid = this._grid;
		this.values = [];
		let availableValues = this.config.items;
		let template = "<select multiple>";
		availableValues.forEach( item => {
			template += `<option value=${item.id}>${item.name}</option>`;
		})
		template += "</select>";
		this.selectField = $(template)
		let thisScope = this;
		this.selectField.on("change", {extra:this}, function(e) {
			setTimeout(() => {
				let values = [];
				let selectedOptions = $(thisScope.selectField).find('option:selected');
				selectedOptions.toArray().forEach(option => {
					values.push({"value": option.value, text: option.innerText});
				});
				
				thisScope.values = values;
			});
		});
		this.selectField.on("keyup", {extra:this}, function(e) {
			
			if (e.keyCode == 9 || e.keyCode == 37 || e.keyCode == 38 || e.keyCode == 39 || e.keyCode == 40) {
				return false;
			}
			
			if (e.keyCode == 13) {
				grid.search();
				return false;
			}
		})
		return $("<div>").append(this.selectField);
	},
	filterValue: function() {
		return JSON.stringify(this.values);
	}
});
jsGrid.fields.multiselect = MultySelectField;