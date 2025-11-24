//
//  File.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//

import Foundation

public final class JCNetworking {
    @MainActor // 标记为主线程 actor，确保并发安全
    public static var shared: JCNetworkClientProtocol = JCNetworkClient()
    
    private init() {}
    
    @MainActor public static func configure(
        config: JCNetworkConfigurable,
        interceptors: [JCRequestInterceptor],
        responseValidator: JCResponseValidator,
        responseDecoder: JCResponseDecoder = DefaultResponseDecoder()
    ) {
        shared = JCNetworkClient(
            config: config,
            interceptors: interceptors,
            responseValidator: responseValidator,
            responseDecoder: responseDecoder
        )
    }
    
    public static func request<T: Decodable>(_ request: JCNetworkRequest) async throws -> T {
        try await shared.request(request)
    }
}
