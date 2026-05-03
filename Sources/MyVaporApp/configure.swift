import Vapor
import Fluent
import FluentMySQLDriver
import NIOSSL

public func configure(_ app: Application) throws {
    var tls = TLSConfiguration.makeClientConfiguration()
    tls.certificateVerification = .none
    
    app.databases.use(
        .mysql(
            hostname: "127.0.0.1",
            port: 3306,
            username: "shin",
            password: "shin",
            database: "plants",
            tlsConfiguration: tls
        ),
        as: .mysql
    )

    app.http.server.configuration.hostname = "0.0.0.0"
    app.http.server.configuration.port = 8080
    
    try routes(app)
}
