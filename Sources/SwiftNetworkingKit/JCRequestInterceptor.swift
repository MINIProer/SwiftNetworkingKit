//
//  File.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//

import Foundation
import Moya
import Alamofire

public protocol JCRequestInterceptor {
    func adapt(_ request: URLRequest, for target: TargetType) throws -> URLRequest
    func retry(_ request: Request, for target: TargetType, dueTo error: Error, completion: @escaping (RetryResult) -> Void)
}

// Moya 拦截器适配器
class MoyaInterceptor: Moya.RequestInterceptor, @unchecked Sendable {
    private let interceptors: [JCRequestInterceptor] // 假设 JCRequestInterceptor 是你的自定义拦截器协议
    
    init(interceptors: [JCRequestInterceptor]) {
        self.interceptors = interceptors
    }
    
    // 实现 Moya.RequestInterceptor 的 required 方法
    func adapt(_ request: URLRequest, for target: TargetType) throws -> URLRequest {
        var adaptedRequest = request
        for interceptor in interceptors {
            adaptedRequest = try interceptor.adapt(adaptedRequest, for: target)
        }
        return adaptedRequest
    }
    
    func retry(_ request: Request, for target: TargetType, dueTo error: Error, completion: @escaping (RetryResult) -> Void) {
        completion(.doNotRetry)
    }
}
