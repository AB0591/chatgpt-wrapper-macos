//
//  ConversationManager.swift
//  chatgpt-wrapper
//
//  Created by Arlan Brown on 3/14/26.
//

import Foundation
import WebKit

enum ConversationManagerError: LocalizedError {
    case unavailableContext
    case unavailableComposer

    var errorDescription: String? {
        switch self {
        case .unavailableContext:
            return "Could not gather enough conversation context from the current chat."
        case .unavailableComposer:
            return "Could not prepare a new chat composer. Please try again after the page finishes loading."
        }
    }
}

final class ConversationManager {
    static let freshChatURL = URL(string: "https://chatgpt.com/")!

    private let recentArticleLimit = 8
    private let recentContextCharacterLimit = 6000

    func buildContinuationPrompt(
        in webView: WKWebView,
        completion: @escaping (Result<String, ConversationManagerError>) -> Void
    ) {
        evaluateJSONString(in: webView, script: recentContextScript) { jsonString in
            guard
                let payload = Self.decodeJSONObject(jsonString),
                let context = payload["context"] as? String
            else {
                completion(.failure(.unavailableContext))
                return
            }

            let trimmedContext = Self.normalizedText(context)

            guard !trimmedContext.isEmpty else {
                completion(.failure(.unavailableContext))
                return
            }

            let limitedContext = String(trimmedContext.suffix(self.recentContextCharacterLimit))
            let prompt = """
            Here is context from the previous conversation. Please continue from this state.

            \(limitedContext)

            Please preserve important decisions, assumptions, and unfinished work.
            """

            completion(.success(prompt))
        }
    }

    func populateComposer(with prompt: String, in webView: WKWebView, completion: @escaping (Bool) -> Void) {
        let script = populateComposerScript(for: prompt)

        webView.evaluateJavaScript(script) { result, _ in
            completion((result as? Bool) == true)
        }
    }

    private func evaluateJSONString(in webView: WKWebView, script: String, completion: @escaping (String?) -> Void) {
        webView.evaluateJavaScript(script) { result, _ in
            completion(result as? String)
        }
    }

    private static func decodeJSONObject(_ jsonString: String?) -> [String: Any]? {
        guard
            let jsonString,
            let data = jsonString.data(using: .utf8),
            let object = try? JSONSerialization.jsonObject(with: data) as? [String: Any]
        else {
            return nil
        }

        return object
    }

    private static func normalizedText(_ text: String) -> String {
        text
            .replacingOccurrences(of: "\r", with: "\n")
            .components(separatedBy: .newlines)
            .map { $0.trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
            .joined(separator: "\n")
    }

    private func populateComposerScript(for prompt: String) -> String {
        let promptLiteral = Self.javaScriptStringLiteral(prompt)

        return """
        (() => {
          const prompt = \(promptLiteral);
          const composer =
            document.querySelector('#prompt-textarea') ||
            document.querySelector('textarea') ||
            document.querySelector('[contenteditable="true"]');

          if (!composer) {
            return false;
          }

          const dispatchUpdates = (element) => {
            element.dispatchEvent(new Event('input', { bubbles: true }));
            element.dispatchEvent(new Event('change', { bubbles: true }));
          };

          composer.focus();

          if ('value' in composer) {
            composer.value = prompt;
            dispatchUpdates(composer);
            return true;
          }

          composer.textContent = prompt;
          dispatchUpdates(composer);
          return true;
        })();
        """
    }

    private static func javaScriptStringLiteral(_ value: String) -> String {
        let data = try? JSONSerialization.data(withJSONObject: [value])
        let json = data.flatMap { String(data: $0, encoding: .utf8) } ?? "[\"\"]"
        return String(json.dropFirst().dropLast())
    }

    private var recentContextScript: String {
        """
        (() => {
          const normalize = (text) => (text || '').replace(/\\s+/g, ' ').trim();
          const articles = Array.from(document.querySelectorAll('article'));
          const recentArticles = articles.slice(-\(recentArticleLimit));
          let context = normalize(recentArticles.map((article) => article.innerText || '').join('\\n\\n'));

          if (!context) {
            context = normalize(document.body ? document.body.innerText : '');
          }

          if (!context) {
            return JSON.stringify({ context: '' });
          }

          return JSON.stringify({
            context: context.slice(-\(recentContextCharacterLimit))
          });
        })();
        """
    }
}
