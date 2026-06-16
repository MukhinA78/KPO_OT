Ext.define('C.store.CommentsStore', {
    extend: 'Ext.data.Store',
    fields: ['id', 'fileName', 'comment'],
    model: 'C.model.CommentModel',
    autoLoad: true,
    autoSync: false,
    id: 'commentsStore',
    proxy: {
        type: 'ajax',        
        extraParams: {
			"workID" : workID,
			"taskID" : taskID
		},				
		api: {
            read: urlPrefix + '?func=kpowfextention.getDocumentsRemarksValues',
            update: urlPrefix + '?func=kpowfextention.updateDocumentsRemarksValues'
        },
        reader: {
            type: 'json',
            root: 'value',
            successProperty: 'ok'
        },
        writer: {
            type: 'json',
            writeAllFields: true,
            encode: true,
            root: 'value'
        }
    } 
//	, listeners: {
//        load: function (store, records, successful, eOpts) {
//            console.log(store.getProxy());
//       }	
//	}
});