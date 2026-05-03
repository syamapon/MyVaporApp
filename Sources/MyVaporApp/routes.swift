import Vapor

func routes(_ app: Application) throws {
    app.get { req async in
        "It works!"
    }
    
    app.get("photo", ":id") { req async throws -> Photo in
        
        // IDを取得
        guard let id = req.parameters.get("id", as: String.self) else {
            throw Abort(.badRequest, reason: "idが不正です")
        }
        
        // plantテーブルからロード
        let plant = try await Plant.find(id, on: req.db)
        
        // plantInfoテーブルからロード
        let plantInfo = try await PlantInfo.find(plant?.title ?? "", on: req.db)
        
        // Photoを返す
        let photo = Photo(plant, plantInfo)
        return photo
    }
    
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
    
    app.put("photo", ":id") { req async throws -> Plant in
        
        // パラメータ(id)取得
        guard let id = req.parameters.get("id", as: String.self) else {
            throw Abort(.badRequest, reason: "idが不正です")
        }
        
        // リクエストをデコード
        let input = try req.content.decode(Photo.self)
        
        // 作成日の取得
        //let cdate = getCreatedAt(from: input.plant.?.createdAt)
        // 更新対象データの取得
        guard let plant = try await Plant.find(id, on: req.db) else {
            throw Abort(.notFound, reason: "対象データがありません")
        }
        
        // 取得データの設定
        /*
         plant.title = input.title
         plant.createdAt = cdate
         plant.comment = input.comment
         plant.category = input.category
         
         // データ更新
         try await plant.update(on: req.db)
         */
        return plant
    }
    
    
    // IDを指定して、Plantを取得
    app.get("plants", ":id") { req async throws -> Plant in
        // パラメータ(id)取得
        guard let id = req.parameters.get("id", as: String.self) else {
            throw Abort(.badRequest, reason: "idが不正です")
        }
        
        // 更新対象データの取得
        guard let plant = try await Plant.find(id, on: req.db) else {
            throw Abort(.notFound, reason: "対象データがありません")
        }
        return plant
    }
    
    app.get("plants") { req async throws -> [Plant] in
        let plants = try await Plant.query(on: req.db).all()
        return plants
    }
    
    app.get("plantsInfo") { req async throws -> [PlantInfo] in
        var plantsInfo = try await PlantInfo.query(on: req.db).all()
        
        return plantsInfo
    }
    
    app.get("plantsInfo", ":id") { req async throws -> PlantInfo in
        // パラメータ(id)取得
        guard let id = req.parameters.get("id", as: String.self) else {
            throw Abort(.badRequest, reason: "idが不正です")
        }
        
        // 更新対象データの取得
        guard let plantInfo = try await PlantInfo.find(id, on: req.db) else {
            throw Abort(.notFound, reason: "対象データがありません")
        }
        return plantInfo
    }
    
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
            plantInfo = PlantInfo(id: input.updatePlantInfo?.id, aliasName: input.updatePlantInfo?.aliasName, kanjiName: input.updatePlantInfo?.kanjiName, url: input.updatePlantInfo?.url, wiki: input.updatePlantInfo?.wiki, family: input.updatePlantInfo?.family, bloomSeasons: nil, features: input.updatePlantInfo?.features, info: input.updatePlantInfo?.info)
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
            
            try await setPlantInfo.update(on: req.db)
        }
    
        
        
        
        return input
    }
    
    app.post("plants") { req async throws -> Plant in
        
        // リクエストをデコード
        let input = try req.content.decode(CreatePlantRequest.self)
        
        // 作成日の取得
        let cdate = getCreatedAt(from: input.createdAt)
        
        
        let plant = Plant(id: input.id, title: input.title, createdAt: cdate, comment: input.comment, category: input.category)
        try await plant.create(on: req.db)
        return plant
    }
    
    app.put("plants", ":id") { req async throws -> Plant in
        
        // パラメータ(id)取得
        guard let id = req.parameters.get("id", as: String.self) else {
            throw Abort(.badRequest, reason: "idが不正です")
        }
        
        // リクエストをデコード
        let input = try req.content.decode(UpdatePlantRequest.self)
        
        // 作成日の取得
        let cdate = getCreatedAt(from: input.createdAt)
        // 更新対象データの取得
        guard let plant = try await Plant.find(id, on: req.db) else {
            throw Abort(.notFound, reason: "対象データがありません")
        }
        
        // 取得データの設定
        plant.title = input.title
        plant.createdAt = cdate
        plant.comment = input.comment
        plant.category = input.category
        
        // データ更新
        try await plant.update(on: req.db)
        return plant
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
