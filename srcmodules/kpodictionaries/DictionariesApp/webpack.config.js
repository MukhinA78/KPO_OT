const path = require ( "path" );
const webpack = require('webpack');
module.exports = { 
    entry : { 
        "dictionaries_app.js" : [       
            path.resolve (__dirname , "dist/dictionaries-app/browser/polyfills.js"),  
            path.resolve (__dirname , "dist/dictionaries-app/browser/styles.css"),
            path.resolve (__dirname, "dist/dictionaries-app/browser/scripts.js"),   
            path.resolve (__dirname, "dist/dictionaries-app/browser/main.js"),
            //path.resolve  (__dirname, "dist/dictionaries-app/browser/assets/jquery-3.1.1.min.js"),
            //path.resolve (__dirname, "dist/dictionaries-app/browser/assets/jquery.resizable.min.js")
        ]
    }, 
    output : { 
        filename : "[name]", 
        path : path.resolve ( __dirname, "dist" ) 
    }, 
    module : { 
        rules : [{ 
            test : /\.css$/i, 
            use : [ "style-loader" , "css-loader"]
        }]
    },
    plugins: [
    	new webpack.ProvidePlugin({
        $: "./assets/jquery-3.1.1.min.js",
        jQuery: "./assets/jquery-3.1.1.min.js",
        'window.jQuery': "./assets/jquery-3.1.1.min.js" // For older scripts expecting window.jQuery
    })
    ]
};
  
    





  
  
    

        
        


