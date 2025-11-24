//
//  File.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//

import Foundation
import Moya
import Alamofire

public protocol JCResponseValidator {
    func validate(_ response: Moya.Response) throws
}

public class DefaultResponseValidator: JCResponseValidator {
    public init() {}
    
    public func validate(_ response: Moya.Response) throws {
        // 验证状态码（200-299 为成功）
        guard (200..<300).contains(response.statusCode) else {
            throw JCNetworkError.invalidStatusCode(statusCode: response.statusCode)
        }
        
        // 验证响应数据非空
        guard !response.data.isEmpty else {
            throw JCNetworkError.emptyResponse
        }
    }
}
