//
//  JCNetworkError 2.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//


import Foundation
import Moya

public enum JCNetworkError: Error {
    case invalidStatusCode(statusCode: Int)
    case emptyResponse
    case moyaError(MoyaError)
    case unknown(Error)
    case decodingError(Error) // 新增解码错误类型
    
    public var localizedDescription: String {
        switch self {
        case .invalidStatusCode(let code):
            return "请求失败，状态码：\(code)"
        case .emptyResponse:
            return "响应数据为空"
        case .moyaError(let error):
            return error.localizedDescription
        case .unknown(let error):
            return "未知错误：\(error.localizedDescription)"
        case .decodingError(let error): // 处理解码错误描述
            return "数据解码失败：\(error.localizedDescription)"
        }
    }
}
