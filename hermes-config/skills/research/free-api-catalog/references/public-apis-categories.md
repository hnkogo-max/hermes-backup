# Public-APIs Categories Index

Full list of 50+ categories from https://github.com/public-apis/public-apis

## Full Category List

1. Animals
2. Anime
3. Anti-Malware
4. Art & Design
5. Authentication & Authorization
6. Blockchain
7. Books
8. Business
9. Calendar
10. Cloud Storage & File Sharing
11. Continuous Integration
12. Cryptocurrency
13. Currency Exchange
14. Data Validation
15. Development
16. Dictionaries
17. Documents & Productivity
18. Email
19. Entertainment
20. Environment
21. Events
22. Finance
23. Food & Drink
24. Games & Comics
25. Geocoding
26. Government
27. Health
28. Jobs
29. Machine Learning
30. Music
31. News
32. Open Data
33. Open Source Projects
34. Patent
35. Personality
36. Phone
37. Photography
38. Programming
39. Science & Math
40. Security
41. Shopping
42. Social
43. Sports & Fitness
44. Test Data
45. Text Analysis
46. Tracking
47. Transportation
48. URL Shorteners
49. Vehicle
50. Video
51. Weather

## Key Categories for Development

### Machine Learning
APIs for AI/ML tasks: NLP, computer vision, text generation, sentiment analysis, toxicity detection.

### Development
APIs for code: syntax highlighting, code execution, linting, documentation.

### Data Validation
Email validation, phone verification, geocoding, format checking.

### Open Data
Free datasets: government data, weather, demographics, geography.

### Geocoding
Location services: geocoding, reverse geocoding, distance calculation.

## Extraction Examples

```bash
# Get all categories
curl -sL "https://raw.githubusercontent.com/public-apis/public-apis/master/README.md" | \
  grep -E "^### " | sed 's/^### //'

# Get all APIs in specific category
curl -sL "https://raw.githubusercontent.com/public-apis/public-apis/master/README.md" | \
  awk '/^### Machine Learning/,/^### Music/' | \
  grep -E "^\| \["
```
