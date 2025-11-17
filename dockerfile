# ---------- Build Stage ----------
FROM node:18 AS build
WORKDIR /app

# copy package files first so Docker can cache npm install
COPY package*.json ./
RUN npm install

# allow build-time injection for VITE variables
ARG VITE_API_BASE_URL
ENV VITE_API_BASE_URL=${VITE_API_BASE_URL}

COPY . .
RUN npm run build

# ---------- Production Stage ----------
FROM nginx:stable-alpine
# optional: replace default nginx config if you provide one
COPY nginx.conf /etc/nginx/conf.d/default.conf
COPY --from=build /app/dist /usr/share/nginx/html

EXPOSE 80
CMD ["nginx", "-g", "daemon off;"]
