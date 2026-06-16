Ext.define('C.controller.CommentsCtrl', {
    extend: 'Ext.app.Controller',
    views: ['CommentsView','Editor','TemplatesGrid'],
    stores: ['CommentsStore','TemplatesStore'],
    models: ['CommentModel','TemplateModel'],
    init: function() {
        this.control({
            'commentslist': {
                itemdblclick: this.onEditComment,
                oneditcomment: this.openEditor,
				onShowMessage: this.showMessage
            },
            'templatesgrid': {
                itemclick: this.onItemClick
            }
        });
    },
    onItemClick: function(grid, record, item, index, e, eOpts ){
        //alert(record.get('commentTemplate'))
        chsnTemplate = record.get('Attr_Remark');
        //Ext.getCmp('editorarea').setValue(record.get('commentTemplate'))
    },
    onEditComment: function(grid, record, item, index) {
        this.openEditor(grid,index);
    },
    openEditor: function(grid, rowIndex) {
        savedComment = grid.getStore().getAt(rowIndex).get('comment');
		var documentName = grid.getStore().getAt(rowIndex).get('fileName');
        var view = Ext.widget('editor', {title: documentName});
        commentNum = rowIndex;
        view.show();
    },
    showMessage: function(title, message, icon) {
        Ext.Msg.show({
			title: title,
			msg: message,
			buttons: Ext.Msg.OK,
			icon: icon,
			closable: false,
			height : 120,
			fn: function(btn) {
				if (btn === 'ok') {
					this.hide();
				} else {
					this.hide();
				} 
			}
		});
    }
});