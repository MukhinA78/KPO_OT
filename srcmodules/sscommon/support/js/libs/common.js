
	//С„СѓРЅРєС†РёСЏ СЃРµСЂСЂРёР°Р»РёР·Р°С†РёРё РјРѕРґРµР»Рё ExtJS РІ РјР°СЃСЃРёРІ РјР°СЃСЃРёРІРѕРІ,
	//СЂРµР·СѓР»СЊС‚Р°С‚ РјРѕР¶РЅРѕ СЃРєРѕРЅРІРµСЂС‚РёСЂРѕРІР°С‚СЊ РІ JSON, РєРѕС‚РѕСЂС‹Р№ РїРѕС‚РѕРј РІ Oscript СѓСЃРїРµС€РЅРѕ РёР· JSON РїРµСЂРµРІРѕРґРёС‚СЃСЏ РІ Assoc assoc'РѕРІ
	function serrialiseModelToArrayOfArrays(modelsArray) {
		var dataArray = [];
		Ext.each(modelsArray, function(item, index, array) {
			dataArray.push(item.data); 
		});
		return Ext.encode(dataArray);
	}
	
	
	//С„СѓРЅРєС†РёСЏ РїРѕР»СѓС‡РµРЅРёСЏ СЂР°СЃС€РёСЂРµРЅРёСЏ РёР· РёРјРµРЅРё С„Р°Р№Р»Р°
	function getFileExtension(fileName) {
		return fileName.split('.').pop();
	}