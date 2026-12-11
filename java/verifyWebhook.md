# Receive webhooks and verify the signature

A small HTTP server that checks each request's Standard Webhooks signature against the raw body before it trusts the event, then answers 204.

**Needs:** any scope (this example only uses the webhook secret). Create a key in [Settings → API keys](https://inbox.elasticemail.com/dashboard/settings/apikeys).

## Install

Java 11 or later and Maven. The Inbox Java SDK isn't on Maven Central yet, so build it from its repository and put its classpath in `CLASSPATH`, which `java` reads. From this folder:

```bash
git clone https://github.com/ElasticEmail/elasticemail-inbox-java.git
(cd elasticemail-inbox-java && mvn -q -DskipTests package)
export CLASSPATH="$PWD/elasticemail-inbox-java/target/classes:$PWD/elasticemail-inbox-java/target/lib/*"
```

`mvn package` compiles the SDK and copies its dependencies (OkHttp, Gson) to `target/lib/`. On Windows, separate classpath entries with `;`.

## Configure

| Variable | Value |
| --- | --- |
| `INBOX_API_KEY` | an API key with any scope (this example only uses the webhook secret) |
| `INBOX_WEBHOOK_SECRET` | the `whsec_…` secret from createWebhook |

## Code

```java
import com.elasticemail.inbox.client.Webhooks;
import com.google.gson.JsonElement;
import com.google.gson.JsonObject;
import com.google.gson.JsonParser;
import com.sun.net.httpserver.HttpExchange;
import com.sun.net.httpserver.HttpServer;
import java.io.ByteArrayOutputStream;
import java.io.IOException;
import java.io.InputStream;
import java.net.InetSocketAddress;
import java.nio.charset.StandardCharsets;
import java.util.Collections;
import java.util.Set;
import java.util.concurrent.ConcurrentHashMap;

public class verifyWebhook {
    public static void main(String[] args) throws IOException {
        String secret = System.getenv("INBOX_WEBHOOK_SECRET");
        if (secret == null || secret.isEmpty()) {
            System.err.println("Set INBOX_WEBHOOK_SECRET to the whsec_... secret of your webhook endpoint.");
            System.exit(1);
        }

        // Use a database in production: deliveries can repeat.
        Set<String> seenIds = Collections.newSetFromMap(new ConcurrentHashMap<String, Boolean>());

        HttpServer server = HttpServer.create(new InetSocketAddress("0.0.0.0", 8080), 0);
        server.createContext("/", exchange -> {
            byte[] rawBody = readAll(exchange.getRequestBody());
            if (!"POST".equals(exchange.getRequestMethod())
                    || !Webhooks.verify(secret, exchange.getRequestHeaders(), rawBody)) {
                respond(exchange, 401);
                return;
            }

            JsonObject event = JsonParser.parseString(new String(rawBody, StandardCharsets.UTF_8)).getAsJsonObject();
            if (seenIds.add(event.get("id").getAsString())) {
                JsonElement inboxId = event.get("inbox_id");
                System.out.println(event.get("type").getAsString() + " for inbox "
                        + (inboxId == null || inboxId.isJsonNull() ? null : inboxId.getAsString()));
            }
            respond(exchange, 204);
        });
        server.start();
    }

    static byte[] readAll(InputStream in) throws IOException {
        ByteArrayOutputStream out = new ByteArrayOutputStream();
        byte[] buffer = new byte[8192];
        for (int n; (n = in.read(buffer)) != -1; ) {
            out.write(buffer, 0, n);
        }
        return out.toByteArray();
    }

    static void respond(HttpExchange exchange, int status) throws IOException {
        exchange.sendResponseHeaders(status, -1);
        exchange.close();
    }
}
```

Check the signature against the bytes you received. Parsing the JSON and serialising it again changes them and the check fails.

## Run

```bash
export INBOX_API_KEY=...
export INBOX_WEBHOOK_SECRET=...
java verifyWebhook.java
```
