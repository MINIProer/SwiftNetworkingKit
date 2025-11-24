//
//  File.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//

import Foundation
import Moya
import Alamofire

public protocol JCNetworkClientProtocol: Sendable {
    func request<T: Decodable>(_ request: JCNetworkRequest) async throws -> T
}

public class JCNetworkClient: JCNetworkClientProtocol, @unchecked Sendable {
    private let provider: MoyaProvider<MultiTarget>
    private let config: JCNetworkConfigurable
    private let interceptors: [JCRequestInterceptor]
    private let responseValidator: JCResponseValidator
    private let responseDecoder: JCResponseDecoder
    
    public init(
        config: JCNetworkConfigurable = DefaultNetworkConfig(),
        interceptors: [JCRequestInterceptor] = [],
        responseValidator: JCResponseValidator = DefaultResponseValidator(),
        responseDecoder: JCResponseDecoder = DefaultResponseDecoder()
    ) {
        self.config = config
        self.interceptors = interceptors
        self.responseValidator = responseValidator
        self.responseDecoder = responseDecoder
        
        let session = Session(
            interceptor: MoyaInterceptor(interceptors: interceptors),
            serverTrustManager: config.serverTrustManager
        )
        self.provider = MoyaProvider<MultiTarget>(session: session)
    }
    
    public func request<T: Decodable>(_ request: JCNetworkRequest) async throws -> T {
        // 构建 Moya 请求
        let target = try buildTarget(from: request)
        
        // 手动封装异步请求（使用 withCheckedThrowingContinuation）
        let response = try await withCheckedThrowingContinuation { continuation in
            provider.request(target) { result in
                switch result {
                case .success(let moyaResponse):
                    // 复制响应数据到本地，避免数据竞争
                    let data = moyaResponse.data
                    let statusCode = moyaResponse.statusCode
                    let response = Response(statusCode: statusCode, data: data)
                    continuation.resume(returning: response)
                case .failure(let error):
                    continuation.resume(throwing: error)
                }
            }
        }
        
        // 验证响应
        try responseValidator.validate(response)
        
        // 解码响应
        return try responseDecoder.decode(T.self, from: response.data)
    }
    
    private func buildTarget(from request: JCNetworkRequest) throws -> MultiTarget {
        // 定义一个临时的 Target 类型，遵循 TargetType 协议
        struct TemporaryTarget: TargetType {
            let baseURL: URL
            let path: String
            let method: Moya.Method
            let parameters: [String: Any]?
            let parameterEncoding: ParameterEncoding
            let headers: [String: String]?
            
            var task: Task {
                return .requestParameters(
                    parameters: parameters ?? [:],
                    encoding: parameterEncoding
                )
            }
            
            var sampleData: Data { Data() }
        }
        
        // 合并请求头和参数
        var headers = config.headers
        request.headers?.forEach { headers[$0.key] = $0.value }
        
        var parameters = config.parameters
        request.parameters?.forEach { parameters[$0.key] = $0.value }
        
        // 构建遵循 TargetType 的临时 Target
        let target = TemporaryTarget(
            baseURL: config.baseURL,
            path: request.path,
            method: request.method,
            parameters: parameters,
            parameterEncoding: request.parameterEncoding,
            headers: headers
        )
        
        // 用 MultiTarget 包装这个 Target
        return MultiTarget(target)
    }
}
