//
//  File.swift
//  SwiftNetworkingKit
//
//  Created by 姜书伦 on 2025/11/24.
//

import Foundation
import Moya
import Alamofire

public protocol JCNetworkConfigurable: Sendable {
    var baseURL: URL { get }
    var headers: [String: String] { get }
    var parameters: [String: Any] { get }
    var serverTrustManager: ServerTrustManager? { get }
}

public class DefaultNetworkConfig: JCNetworkConfigurable, @unchecked Sendable {
    public var baseURL: URL
    public var headers: [String: String]
    public var parameters: [String: Any]
    public var serverTrustManager: ServerTrustManager?
    
    public init(
        baseURL: URL = URL(string: "https://api.example.com")!,
        headers: [String: String] = [:],
        parameters: [String: Any] = [:],
        serverTrustManager: ServerTrustManager? = nil
    ) {
        self.baseURL = baseURL
        self.headers = headers
        self.parameters = parameters
        self.serverTrustManager = serverTrustManager
    }
}
