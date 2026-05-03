//
//  Plant.swift
//  MyVaporApp
//
//  Created by shinichirou on 2026/04/11.
//

import Vapor
import Fluent


// 植物写真データ（取得用）
final class Photo: Content {
    
    var plant: Plant?
    
    var plantInfo: PlantInfo?
    
    init(_ plant: Plant?, _ plantInfo: PlantInfo?)
    {
        self.plant = plant
        self.plantInfo = plantInfo
    }
}

/// 更新用写真データ
struct UpdatePlantPhoto:  Content  {
    
    let updatePlant: UpdatePlant
    let updatePlantInfo: UpdatePlantInfo?
}

/// Plantテーブル
final class Plant: Model, Content {
    // Name of the table or collection in the database
    static let schema = "plants"

    // Unique identifier for this model
    @ID(custom: "id")
    var id: String?
    
    @Field(key: "title")
    var title: String?
    
    @Field(key: "createdAt")
    var createdAt: Date?
    
    @Field(key: "comment")
    var comment: String?
    
    @Field(key: "category")
    var category: String?
    
    init() {
    }
    
    init(id: String? = nil, title: String?, createdAt: Date?, comment: String?, category: String? ) {
        self.id = id
        self.title = title
        self.createdAt = createdAt
        self.comment = comment
        self.category = category
    }
}

/// PlantInfoテーブル
final class PlantInfo: Model, Content {

    // Name of the table or collection in the database
    static let schema = "plantsInfo"

    @ID(custom: "title")
    var id: String?

    @Field(key: "aliasName")
    var aliasName: String?
    
    @Field(key: "kanjiName")
    var kanjiName: String?
    
    @Field(key: "url")
    var url: String?
    
    @Field(key: "wiki")
    var wiki: String?

    @Field(key: "family")
    var family: String?
    
    @Field(key: "bloomSeasons")
    var bloomSeasons: String?
    
    @Field(key: "features")
    var features: String?
    
    @Field(key: "info")
    var info: String?

    init() {}
    
    init(id: String? = nil, aliasName: String? = nil, kanjiName: String? = nil, url: String? = nil, wiki: String? = nil, family: String? = nil, bloomSeasons: String? = nil, features: String? = nil, info: String? = nil) {
        self.id = id
        //self.title = title
        self.aliasName = aliasName
        self.kanjiName = kanjiName
        self.url = url
        self.wiki = wiki
        self.family = family
        self.bloomSeasons = bloomSeasons
        self.features = features
        self.info = info
    }
}

struct CreatePlantRequest: Content {
    let id: String
    let createdAt: String
    let title: String?
    let comment: String?
    let category: String?
}

struct UpdatePlantRequest: Content {
    let id: String
    let createdAt: String
    let title: String?
    let comment: String?
    let category: String?
}




/// 更新用植物個体データ
struct UpdatePlant: Content  {
    let id: String
    let createdAt: String
    let title: String?
    let comment: String?
    let category: String?
}

/// 更新用植物共通データ
struct UpdatePlantInfo: Content  {
    let id: String
    //let title: String
    let aliasName: String?
    let kanjiName: String?
    let url: String?
    let wiki: String?
    let family: String?
    let bloomSeansons: String?
    let features: String?
    let info: String?
}

