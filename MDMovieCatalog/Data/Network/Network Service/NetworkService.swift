//
//  NetworkService.swift
//  MDMovieCatalog
//
//  Created by Stanislav Deinekin on 31.10.2026.
//

import Foundation

final class NetworkService {
    weak var tokenRefresher: TokenRefresher?
    
    private let session: NetworkSessionProtocol
    private let kinopoiskAPIKey: String
    
    private let decoder = JSONDecoder()
    
    init(
        session: NetworkSessionProtocol,
        kinopoiskAPIKey: String
    ) {
        self.session = session
        self.kinopoiskAPIKey = kinopoiskAPIKey
    }
    
    func request<T: Decodable>(
        endpoint: Endpoint,
        completion: @escaping (Result<T, NetworkServiceError>) -> Void
    ) {
        performRequest(endpoint: endpoint) { [self] result in
            switch result {
            case .success(let (data, _)):
                do {
                    let decodedResult = try self.decode(data, to: T.self)
                    completion(.success(decodedResult))
                } catch let error as NetworkServiceError {
                    completion(.failure(error))
                } catch {
                    completion(.failure(.unknown(error)))
                }
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
    func requestWithoutResponse(
        endpoint: Endpoint,
        completion: @escaping (Result<Void, NetworkServiceError>) -> Void
    ) {
        performRequest(endpoint: endpoint) { result in
            switch result {
            case .success:
                completion(.success(()))
            case .failure(let error):
                completion(.failure(error))
            }
        }
    }
    
}

extension NetworkService {
    private func performRequest(
        endpoint: Endpoint,
        isRetry: Bool = false,
        completion: @escaping (Result<(Data, HTTPURLResponse), NetworkServiceError>) -> Void
    ) {
        let request: URLRequest
        do {
            request = try makeRequest(endpoint: endpoint)
        } catch let error as NetworkServiceError {
            completion(.failure(error))
            return
        } catch {
            completion(.failure(.unknown(error)))
            return
        }
        
        session.data(for: request) { [self] result in
            switch result {
            case .success(let (data, response)):
                completion(.success((data, response)))

            case .failure(let error):
                guard case .requestFailed(let status, _) = error,
                      status == .unauthorized,
                      endpoint.host.supportsTokenRefresh else {
                    completion(.failure(error))
                    return
                }

                handleUnauthorized(endpoint: endpoint, isRetry: isRetry, completion: completion)
            }
        }
    }

    private func handleUnauthorized(
        endpoint: Endpoint,
        isRetry: Bool,
        completion: @escaping (Result<(Data, HTTPURLResponse), NetworkServiceError>) -> Void
    ) {
        guard !isRetry,
              !(endpoint is AuthEndpointProtocol),
              let tokenRefresher = tokenRefresher else {
            completion(.failure(.unauthorized))
            return
        }

        tokenRefresher.refreshToken { [self] success in
            if success {
                performRequest(endpoint: endpoint, isRetry: true, completion: completion)
            } else {
                completion(.failure(.unauthorized))
            }
        }
    }
    
    private func makeRequest(endpoint: Endpoint) throws -> URLRequest {
        var components = URLComponents()
        components.scheme = "https"
        components.host = endpoint.host.host
        components.path = endpoint.path.hasPrefix("/") ? endpoint.path : "/" + endpoint.path
        components.queryItems = endpoint.queryItems
        
        guard let url = components.url else {
            throw NetworkServiceError.invalidURL
        }
        
        var request = URLRequest(url: url)
        request.httpMethod = endpoint.method.rawValue
        
        var headers = endpoint.host.baseHeaders(token: token(for: endpoint.host))

        if let endpointHeaders = endpoint.headers {
            headers.merge(endpointHeaders) { _, new in new }
        }
        
        request.allHTTPHeaderFields = headers
        request.httpBody = endpoint.body
        
        return request
    }
    
    private func token(for host: APIHost) -> String {
        switch host {
        case .kreosoft:
            return tokenRefresher?.currentToken ?? ""
        case .kinopoisk:
            return kinopoiskAPIKey
        }
    }
    
    private func decode<T: Decodable>(_ data: Data, to type: T.Type) throws -> T {
        do {
            return try decoder.decode(type, from: data)
        } catch {
            throw NetworkServiceError.decodingFailed(error)
        }
    }
}
