import { useEffect, useState } from "react";
import api from "./api/axios";

export default function App() {
  const [status, setStatus] = useState("loading");
  const [data, setData] = useState(null);

  useEffect(() => {
    api
      .get("/ping")
      .then((res) => {
        setData(res.data);
        setStatus("ok");
      })
      .catch(() => setStatus("error"));
  }, []);

  return (
    <div className="container py-5">
      <div className="card shadow-sm">
        <div className="card-body">
          <h4 className="card-title">
            <i className="bi bi-shield-check me-2"></i>License Management System
          </h4>
          {status === "loading" && <div className="spinner-border text-primary" />}
          {status === "ok" && (
            <div className="alert alert-success mb-0">
              Backend connected: {data.service} is {data.status}
            </div>
          )}
          {status === "error" && (
            <div className="alert alert-danger mb-0">Cannot reach backend</div>
          )}
        </div>
      </div>
    </div>
  );
}