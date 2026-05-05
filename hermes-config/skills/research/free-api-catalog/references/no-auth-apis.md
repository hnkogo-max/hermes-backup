# No-Auth APIs (Ready to Use)

Curated list of APIs from public-apis that work **without authentication**.

## Computer Vision
| API | URL | Description |
|-----|-----|-------------|
| OpenVisionAPI | https://openvisionapi.com | Open source computer vision |

## Weather
| API | URL | Description |
|-----|-----|-------------|
| Open-Meteo | https://open-meteo.com | Global weather, no API key needed |

## Data & Geolocation
| API | URL | Description |
|-----|-----|-------------|
| REST Countries | https://restcountries.com | Country data, flags, currencies |
| GeoJS | https://geojs.io | IP geolocation, country lookup |

## Testing & Development
| API | URL | Description |
|-----|-----|-------------|
| JSONPlaceholder | https://jsonplaceholder.typicode.com | Fake REST API for testing |
| HTTP Cat | https://http.cat | Cat images for HTTP status codes |
| HTTP Dog | https://http.dog | Dog images for HTTP status codes |
| RandomUser | https://randomuser.me | Generate fake user data |

## Entertainment
| API | URL | Description |
|-----|-----|-------------|
| The Cat API | https://thecatapi.com | Cat images (limited without key) |
| Dog CEO | https://dog.ceo/dog-api/ | Random dog images |
| PlaceKitten | https://placekitten.com | Placeholder kitten images |
| PlaceBear | https://placebear.com | Placeholder bear images |
| PlaceDog | https://place.dog | Placeholder dog images |

## Quick Usage Examples

### OpenVisionAPI
```bash
curl "https://api.openvisionapi.com/api/v1/predict" \
  -X POST \
  -F "image=@photo.jpg"
```

### Open-Meteo
```bash
# Current weather
url="https://api.open-meteo.com/v1/forecast"
curl -s "${url}?latitude=55.7558&longitude=37.6173&current_weather=true"
```

### REST Countries
```bash
curl -s "https://restcountries.com/v3.1/name/russia"
```

### JSONPlaceholder
```bash
# Test GET
curl -s "https://jsonplaceholder.typicode.com/posts/1"

# Test POST
curl -sX POST "https://jsonplaceholder.typicode.com/posts" \
  -H "Content-Type: application/json" \
  -d '{"title":"foo","body":"bar","userId":1}'
```
