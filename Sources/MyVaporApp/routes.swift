import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "It works!"
    }
    
    app.get("photo", ":id") { req async throws -> Photo in
        
        // IDを取得
        guard let id = req.parameters.get("id", as: String.self) else {
            throw Abort(.badRequest, reason: "　idが不正です")
        }
        
        // plantテーブルからロード
        let plant = try await Plant.find(id, on: req.db)
        
        // plantInfoテーブルからロード
        let plantInfo = try await PlantInfo.find(plant?.title ?? "", on: req.db)
        
        // Photoを返す
        let photo = Photo(plant, plantInfo)
        return photo
    }
    
    app.get("plantInfo", ":title") { req async throws -> PlantInfo in
        
        guard let title = req.parameters.get("title", as: String.self) else {
            throw Abort(.badRequest, reason: "titleが不正です")
        }
        
        // title で検索（findではなくquery）
        guard let plantInfo = try await PlantInfo.find(title, on: req.db)
        else {
            throw Abort(.notFound)
        }
        return plantInfo
    }
    
    // DBに登録されたplant, plantInfoを取得する
    app.get("photos") { req async throws -> [Photo] in
        
        let plants = try await Plant.query(on: req.db).all()
        
        let plantInfos: [PlantInfo] = try await PlantInfo.query(on: req.db).all()
        
        var photos: [Photo] = []
        
        for plant in plants {
            
            let photo: Photo = .init(plant, nil)
            
            if let plantInfo = plantInfos.filter{ $0.id == plant.title }.first {
                photo.plantInfo = plantInfo
            }
            
            photos.append(photo)
        }
        
        return photos
    }

    // plant, plantInfoをDBに登録・更新を行う
    app.post("photo") { req async throws -> UpdatePlantPhoto in
        
        // 入力データ取得
        let input = try req.content.decode(UpdatePlantPhoto.self)
        let cdate = getCreatedAt(from: input.updatePlant.createdAt)
        
        // plantテーブルに登録
        var plant = try await Plant.find(input.updatePlant.id, on: req.db)
        if plant == nil {
            // DB登録なし
            plant = Plant(id: input.updatePlant.id, title: input.updatePlant.title, createdAt: cdate, comment: input.updatePlant.comment, category: nil)
            try await plant!.create(on: req.db)
        }
        else {
            // DB登録あり
            let setPlant = plant!
            setPlant.title = input.updatePlant.title
            setPlant.comment = input.updatePlant.comment
            setPlant.category = input.updatePlant.category
            try await setPlant.update(on: req.db)            
        }
        
        // plantInfoテーブルに登録
        var plantInfo = try await PlantInfo.find(input.updatePlantInfo?.id, on: req.db)
        if plantInfo == nil {
            plantInfo = PlantInfo(id: input.updatePlantInfo?.id, aliasName: input.updatePlantInfo?.aliasName, kanjiName: input.updatePlantInfo?.kanjiName,
                                  url: input.updatePlantInfo?.url, wiki: input.updatePlantInfo?.wiki, family: input.updatePlantInfo?.family,
                                  bloomSeasons: input.updatePlantInfo?.bloomSeansons, features: input.updatePlantInfo?.features, info: input.updatePlantInfo?.info)
            try await plantInfo!.create(on: req.db)
        }
        else {
            let setPlantInfo = plantInfo!
            setPlantInfo.aliasName = input.updatePlantInfo?.aliasName
            setPlantInfo.kanjiName = input.updatePlantInfo?.kanjiName
            setPlantInfo.url = input.updatePlantInfo?.url
            setPlantInfo.wiki = input.updatePlantInfo?.wiki
            setPlantInfo.family = input.updatePlantInfo?.family
            setPlantInfo.info = input.updatePlantInfo?.info
            setPlantInfo.features = input.updatePlantInfo?.features
            setPlantInfo.bloomSeasons = input.updatePlantInfo?.bloomSeansons
            
            try await setPlantInfo.update(on: req.db)
        }
    
        return input
    }
    
}

/// 日付を文字列から取得
/// - Parameter dateString: 日付を表す文字列
/// - Returns: 文字列が示す日付
func getCreatedAt(from dateString: String) -> Date? {
    
    let formatter = DateFormatter()
    formatter.dateFormat = "yyyy-MM-dd HH:mm:ss"
    let cdate = formatter.date(from: dateString)
    
    return cdate
}
