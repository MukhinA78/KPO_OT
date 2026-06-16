Ext.onReady(function() {
	Ext.namespace('Hl');

	Ext.define('Hl.grid.property.Grid1', {
		extend: 'Ext.grid.Panel',
		stateful: true,
	   // alias: 'widget.propertygrid',

		alternateClassName: 'Hl.grid.PropertyGrid',
		
		valueField: 'value',
		currentComboId: '',
		nameField: 'name',
		
		enableColumnMove: false,
		columnLines: true,
		stripeRows: false,
		trackMouseOver: false,
		clicksToEdit: 1,
		enableHdMenu: false,
		uses: [
		   'Ext.grid.plugin.CellEditing',
		   'Ext.grid.property.Store',
		   'Hl.grid.property.HeaderContainer',
		   'Ext.XTemplate',
		   'Ext.grid.CellEditor',
		   'Ext.form.field.Date',
		   'Ext.ux.DateTime',
		   'Ext.ux.MoreFields',
		   'Ext.form.field.Text',
		   'Ext.form.field.Number',
		   'Ext.form.field.ComboBox'
		],
		customRenderers:{
			'string': function(value){
				return decodeURIComponent(value);
			}
		},
		initComponent : function(){
			var me = this;

			me.addCls(Ext.baseCSSPrefix + 'property-grid');
			me.plugins = me.plugins || [];

			
			me.plugins.push(new Ext.grid.plugin.CellEditing({
				clicksToEdit: me.clicksToEdit,
				startEdit: function(record, column) {
					return this.self.prototype.startEdit.call(this, record, me.headerCt.child('#' + me.valueField));
				}
			}));

			// 
			
			
			me.selModel = {
				selType: 'cellmodel',
				onCellSelect: function(position) {
					if (position.column != 1) {
						position.column = 1;
					}
					return this.self.prototype.onCellSelect.call(this, position);
				},
				onEditorTab: function(editingPlugin, e) {
					var me = this,
						direction = e.shiftKey ? 'left' : 'right',
						position  = me.move(direction, e);
					// Navigation had somewhere to go.... not hit the buffers.
					if (position) {
						// If we were able to begin editing clear the wasEditing flag. It gets set during navigation off an active edit.
						if (editingPlugin.startEditByPosition(position)) {
							me.wasEditing = true;
						}
						// If we could not continue editing...
						// Set a flag that we should go back into editing mode upon next onKeyTab call
						else {
							me.wasEditing = true;
							if (!position.columnHeader.dataIndex) {
								me.onEditorTab(editingPlugin, e);
							}
						}
					}
				}
			};
			me.customRenderers = me.customRenderers || {};
			me.customEditors = me.customEditors || {};

			me.store = Ext.data.StoreManager.lookup(me.store || 'ext-empty-store');
			if (!me.store) {
			//	me.propStore = me.store = new Ext.grid.property.Store(me, me.source);
			}

			if (me.sortableColumns) {
				//me.store.sort('name', 'ASC');
			}
			me.columns = new Hl.grid.property.HeaderContainer(me, me.store);

			me.addEvents(
				'beforepropertychange',
				
				'propertychange'
			);
			me.callParent();

			
			me.getView().walkCells = this.walkCells;
			
			
			
			var moreFieldEditor = new Ext.grid.CellEditor({ 
				field: new Ext.ux.MoreFields({selectOnFocus: true}),//new Ext.form.field.Number({selectOnFocus: true}), //
				listeners: {
					beforeHide: function(){
						//console.log('ed Hide')
					}
				}
			});
			
			moreFieldEditor.on("show", function(editor, event){
				editor.field.fireEvent('focus', editor.field, event);
			});
			
			var dateTimeEditor = new Ext.grid.CellEditor({ 
				field: new Ext.ux.DateTime({selectOnFocus: true}),//new Ext.form.field.Number({selectOnFocus: true}), //
				listeners: {
					beforeHide: function(){
						//console.log('ed Hide')
					}
				}
			});
			// выделяем первый инпут даты при запуске editer
			dateTimeEditor.on("show", function(editor, event){
				editor.field.fireEvent('focus', editor.field, event);
			});
			
			var textEditor = Ext.extend(Ext.grid.CellEditor, {
				/**
				* Initializes the component.
				*/
				initComponent: function() {
					var me = this,
					field = me.field = Ext.ComponentManager.create(me.field, 'textfield');

					me.mon(field, {
						scope: me,
						blur: {
							fn: me.onFieldBlur
						}
					});

					me.callParent(arguments);
				}
			});
			
			
			var textEdit = new textEditor({ 
				field: new Ext.form.field.Text({
					selectOnFocus: true
				})
			});

			var numberEditor = Ext.extend(Ext.grid.CellEditor, {
				/**
				* Initializes the component.
				*/
				initComponent: function() {
					var me = this;
					me.callParent(arguments);
				},
				getValue : function() {
					var value = this.field.getValue();
					if (value === null){
						value = '';
					}
					return value;
				}
			});
				
			me.editors = {
				'date'    : new Ext.grid.CellEditor({ field: new Ext.form.field.Date({selectOnFocus: true})	}),
				'dateTime': dateTimeEditor,
				'stringext': moreFieldEditor,
				'string'  : textEdit,
				'textarea'  : new Ext.grid.CellEditor({ 
					field: new Ext.form.field.TextArea({
						selectOnFocus: true, 
						height: 100
					}),
					completeOnEnter:false,
					listeners: {
						// увеличиваем высоту строки, для красоты
						'beforestartedit': function( that, boundEl, value, eOpts){
							//console.log(boundEl)
							Ext.fly(boundEl.parent()).setHeight(100, false);
						}
					}
				}),
				'number'  : new numberEditor({ 
					field: new Ext.form.field.Number({selectOnFocus: true})
				}),
				'boolean' : new Ext.grid.CellEditor({ field: new Ext.form.field.ComboBox({
					editable: false,
					store: [[ true, me.headerCt.trueText ], [false, me.headerCt.falseText ]]
				})}),
				'combobox' : 'combobox'
			};

			me.store.on('update', me.onUpdate, me);
			me.on('beforehide', function(){
				// для самописных компонентов, чтобы спрятать их со 100% вероятностью
				if(me.currentEditor !== undefined){
					me.currentEditor.completeEdit();
				}
			}, me);
			
			// устанавливаем высоту для строки для некоторых эдиторов
			me.on('beforeselect', function(cellModel, record, row, column){
				var htmlElement = cellModel.view.getNode(record);
				if (me.lastRowRecord != record){
				/*
					if(record.get('type') == 'textarea'){
						Ext.fly(htmlElement).setHeight(100, false)
					}
					*/	
					// шаманство с клик евентом, чтобы едитор всегда показывался после анимации
					if(me.isRecordEditable(record)){
						$('td:last', htmlElement).trigger('click');
					}
				}
			
			});
			
		
			me.on('beforedeselect', function(cellModel, record, row, column){
				//if(record.get('type') == 'textarea'){
					var htmlElement = cellModel.view.getNode(record);
					//console.log(htmlElement)
					Ext.fly(htmlElement).setHeight(20, false);
				//}
				me.lastRowRecord = record;
			});
		
		},
		onUpdate : function(store, record, operation) {
			var me = this,
				v, oldValue, vId, comboStore;
			if (me.rendered && operation == Ext.data.Model.EDIT) {
				//record.set('valueId', me.currentComboId);
				vId = me.currentComboId;//record.get('valueId');
				me.currentComboId = '';
				v = record.get(me.valueField);
				oldValue = record.modified.value;
				if(Ext.isDate(v)){
					v = Ext.util.Format.date(v, 'd.m.Y H:i');
				}

				if (me.fireEvent('beforepropertychange', record, v, vId,  oldValue) !== false) {
					if (me.source) {
						me.source[record.getId()] = v;
					}
					record.commit();
					me.fireEvent('propertychange', me.source, record, v, oldValue);
				} else {
					record.reject();
				}
			}
			//store.sync();
		},

		
		walkCells: function(pos, direction, e, preventWrap, verifierFn, scope) {
			if (direction == 'left') {
				direction = 'up';
			} else if (direction == 'right') {
				direction = 'down';
			}
			pos = Ext.view.Table.prototype.walkCells.call(this, pos, direction, e, preventWrap, verifierFn, scope);
			if (!pos.column) {
				pos.column = 1;
			}
			return pos;
		},

		isRecordEditable: function(record){
			//console.log(record.get('type'),record.get('readOnly'), (record.get('type') == 'itemref' || record.get('readOnly'))? false: true)
			return (record.get('type') == 'itemref' || record.get('readOnly'))? false: true;
		},
		
		getCellEditor : function(record, column) {
			var me = this,
				propName = record.get(me.nameField),
				val = record.get(me.valueField),
				editor = me.customEditors[propName];
	
			if (editor) {
				if (!(editor instanceof Ext.grid.CellEditor)) {
					if (!(editor instanceof Ext.form.field.Base)) {
						editor = Ext.ComponentManager.create(editor, 'textfield');
					}
					editor = me.customEditors[propName] = new Ext.grid.CellEditor({ field: editor });
				}
				
			} else if (record.get('type') == 'TimeDate') {
				editor = me.editors.dateTime;
			} else if (record.get('type') == 'Date') {
				editor = me.editors.date;
			} else if(!me.isRecordEditable(record)){
				editor = false;
			} else if(record.get('type') == 'textarea'){
				editor = me.editors.textarea;
			} else if(record.get('multivalue') && record.get('dataType') == 'valStr'){
				editor = me.editors.stringext;
			} else if (Ext.isNumber(val) || record.get('type') == 'spin') {
				editor = me.editors.number;
			} else if(record.get('type') == 'combobox1'){
				// вынесено сюда, тк для инициалиции нужны данные конкретного рекорда
				editor = new Ext.grid.CellEditor({ 
					field: new Hl.ComboBox({
						//editable: false,
						selectOnFocus: true,
						store: Ext.CARDData.attributesStores[record.get('store')],
						queryMode: 'local',
						displayField: 'name',
						valueField: 'name',
						enableKeyEvents: true,
						listeners: {
							select: function(store, obj, e) {
								me.currentComboId = obj[0].data.id;
								record.set('valueId', me.currentComboId);
								//return false;
							}
						}
					})
				});
			} else if(record.get('type') == 'combobox'){
				// вынесено сюда, тк для инициалиции нужны данные конкретного рекорда
				editor = new Ext.grid.CellEditor({ 
					field: new Hl.ComboBox({
						//editable: false,
						selectOnFocus: true,
						store: Ext.CARDData.attributesStores[record.get('store')],
						queryMode: 'local',
						displayField: 'name',
						valueField: 'name',
						enableKeyEvents: true,
						listeners: {
							select: function(store, obj, e) {
								me.currentComboId = obj[0].data.id;
								record.set('valueId', me.currentComboId);
								//return false;
							}
						}
					})
				});
			} else if (Ext.isBoolean(val)) {
				editor = me.editors['boolean'];
			} else {
				editor = me.editors.string;
			}

			me.currentEditor = editor;
			editor.editorId = propName;
			return editor;
		},

		
		beforeDestroy: function() {
			var me = this;
			me.callParent();
			me.destroyEditors(me.editors);
			me.destroyEditors(me.customEditors);
			delete me.source;
		},

		destroyEditors: function (editors) {
			for (var ed in editors) {
				if (editors.hasOwnProperty(ed)) {
					Ext.destroy(editors[ed]);
				}
			}
		},

		
		setSource: function(source) {
			this.source = source;
			this.propStore.setSource(source);
		},

		
		getSource: function() {
			return this.propStore.getSource();
		},

		
		setProperty: function(prop, value, create) {
			this.propStore.setValue(prop, value, create);
		},

		
		removeProperty: function(prop) {
			this.propStore.remove(prop);
		}

	});
	
	
	
	

    
});

