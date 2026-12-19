"""Optional PyMC/PyMC-BART helpers for bayesAgriFlow 0.4.0.

The module is imported only when an explicit PyMC model is fitted.
"""

def _imports():
    import numpy as np
    import pymc as pm
    import pymc_bart as pmb
    import arviz as az
    return np, pm, pmb, az


def fit_bart(X, y, family="gaussian", trees=50, alpha=0.95, beta=2.0,
             leaf_response="constant", draws=1000, tune=1000, chains=4,
             cores=4, blas_cores=4, seed=20260824, target_accept=0.95,
             max_treedepth=12):
    np, pm, pmb, az = _imports()
    X = np.asarray(X, dtype=float)
    y = np.asarray(y)
    with pm.Model() as model:
        X_data = pm.Data("X_data", X)
        mu = pmb.BART("mu", X_data, y, m=int(trees), alpha=float(alpha),
                      beta=float(beta), response=str(leaf_response))
        scalar_names = []
        if family == "gaussian":
            scale = float(np.std(y, ddof=1)) if len(y) > 1 else 1.0
            if not np.isfinite(scale) or scale <= 0:
                scale = 1.0
            sigma = pm.HalfStudentT("sigma", nu=3, sigma=scale)
            pm.Normal("y_obs", mu=mu, sigma=sigma, observed=y, shape=mu.shape)
            scalar_names = ["sigma"]
        elif family == "bernoulli":
            pm.Bernoulli("y_obs", logit_p=mu, observed=y, shape=mu.shape)
        else:
            raise ValueError("PyMC-BART in bayesAgriFlow 0.4.0 supports gaussian and bernoulli families.")
        kwargs = dict(draws=int(draws), tune=int(tune), chains=int(chains),
                      cores=int(cores), blas_cores=int(blas_cores),
                      random_seed=int(seed), progressbar=False)
        if family == "gaussian":
            kwargs["nuts"] = {"target_accept": float(target_accept),
                              "max_treedepth": int(max_treedepth)}
        idata = pm.sample(**kwargs)
        # PyMC >= 6 deprecates idata_kwargs={"log_likelihood": True};
        # compute the log-likelihood group explicitly (needed by az.loo).
        if hasattr(pm, "compute_log_likelihood"):
            idata = pm.compute_log_likelihood(idata)
    scalar_draws = np.empty((0, 0), dtype=float)
    if scalar_names:
        cols = []
        for nm in scalar_names:
            cols.append(np.asarray(idata.posterior[nm]).reshape(-1))
        scalar_draws = np.column_stack(cols)
    return {
        "model": model,
        "idata": idata,
        "X_train": X,
        "X_data": X_data,
        "bart_rv": mu,
        "family": family,
        "scalar_names": scalar_names,
        "scalar_draws": scalar_draws,
    }


def predict_bart(pyfit, Xnew, pred_type="mean", seed=20260824):
    np, pm, pmb, az = _imports()
    Xnew = np.asarray(Xnew, dtype=float)
    model = pyfit["model"]
    idata = pyfit["idata"]
    X_train = pyfit["X_train"]
    family = pyfit["family"]
    try:
        with model:
            pm.set_data({"X_data": Xnew})
            pp = pm.sample_posterior_predictive(
                idata, var_names=["mu"], predictions=True,
                random_seed=int(seed), progressbar=False
            )
        mu = np.asarray(pp.predictions["mu"])
        mu = mu.reshape((-1, Xnew.shape[0]))
    finally:
        with model:
            pm.set_data({"X_data": X_train})
    if pred_type == "mean":
        if family == "bernoulli":
            return {"draws": 1.0 / (1.0 + np.exp(-mu))}
        return {"draws": mu}
    rng = np.random.default_rng(int(seed))
    if family == "gaussian":
        sig = np.asarray(idata.posterior["sigma"]).reshape(-1)
        if sig.size != mu.shape[0]:
            sig = np.resize(sig, mu.shape[0])
        return {"draws": rng.normal(mu, sig[:, None])}
    if family == "bernoulli":
        p = 1.0 / (1.0 + np.exp(-mu))
        return {"draws": rng.binomial(1, p).astype(float)}
    raise ValueError("Unsupported BART prediction family")


def variable_inclusion(pyfit, labels):
    np, pm, pmb, az = _imports()
    inc, labs = pmb.get_variable_inclusion(
        pyfit["idata"], pyfit["X_train"], model=pyfit["model"],
        bart_var_name="mu", labels=list(labels)
    )
    return {"inclusion": np.asarray(inc, dtype=float), "labels": list(labs)}


def diagnostics(pyfit):
    np, pm, pmb, az = _imports()
    idata = pyfit["idata"]
    sm = az.summary(idata, kind="diagnostics")
    def finite_stat(col, fn, default=float("nan")):
        if col not in sm.columns:
            return default
        vals = np.asarray(sm[col], dtype=float)
        vals = vals[np.isfinite(vals)]
        return float(fn(vals)) if vals.size else default
    div = 0
    try:
        div = int(np.asarray(idata.sample_stats["diverging"]).sum())
    except Exception:
        div = 0
    return {
        "max_rhat": finite_stat("r_hat", np.max),
        "min_ess_bulk": finite_stat("ess_bulk", np.min),
        "min_ess_tail": finite_stat("ess_tail", np.min),
        "divergences": div,
    }


def loo_summary(pyfit):
    np, pm, pmb, az = _imports()
    z = az.loo(pyfit["idata"], pointwise=True)
    # arviz >= 1.0 renamed elpd_loo -> elpd and p_loo -> p.
    return {
        "elpd_loo": [float(getattr(z, "elpd_loo", z.elpd))],
        "se": [float(z.se)],
        "p_loo": [float(getattr(z, "p_loo", z.p))],
        "n_samples": [int(z.n_samples)],
        "n_data_points": [int(z.n_data_points)],
        "warning": [bool(z.warning)],
    }


def compare_models(idatas, names):
    np, pm, pmb, az = _imports()
    mapping = {str(n): x for n, x in zip(names, idatas)}
    z = az.compare(mapping, ic="loo")
    out = {"model": list(z.index.astype(str))}
    for col in z.columns:
        vals = z[col].tolist()
        out[str(col)] = vals
    return out
