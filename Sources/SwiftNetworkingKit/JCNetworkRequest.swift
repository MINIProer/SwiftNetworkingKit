//
//  File.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//

import Foundation
import Moya
import Alamofire

public struct JCNetworkRequest {
    public let path: String
    public let method: Moya.Method
    public let parameters: [String: Any]?
    public let parameterEncoding: ParameterEncoding
    public let headers: [String: String]?
    
    public init(
        path: String,
        method: Moya.Method = .get,
        parameters: [String: Any]? = nil,
        parameterEncoding: ParameterEncoding = URLEncoding.default,
        headers: [String: String]? = nil
    ) {
        self.path = path
        self.method = method
        self.parameters = parameters
        self.parameterEncoding = parameterEncoding
        self.headers = headers
    }
}
