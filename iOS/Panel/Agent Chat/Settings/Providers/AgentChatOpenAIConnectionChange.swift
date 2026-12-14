enum AgentChatOpenAIConnectionChange: Encodable {
    case save(id: String?, name: String, baseURL: String, model: String, apiKey: String?)
    case delete(id: String)
    case use(id: String)
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        switch self {
        case let .save(id, name, baseURL, model, apiKey):
            try container.encode("save", forKey: .action)
            try container.encodeIfPresent(id, forKey: .uuid)
            try container.encode(name, forKey: .name)
            try container.encode(baseURL, forKey: .baseURL)
            try container.encode(model, forKey: .model)
            try container.encodeIfPresent(apiKey, forKey: .apiKey)
            
        case .delete(let id):
            try container.encode("delete", forKey: .action)
            try container.encode(id, forKey: .uuid)
            
        case .use(let id):
            try container.encode("use", forKey: .action)
            try container.encode(id, forKey: .uuid)
        }
    }
    
    private enum CodingKeys: String, CodingKey {
        case action, uuid, name, model
        case baseURL = "base_url"
        case apiKey = "api_key"
    }
}
