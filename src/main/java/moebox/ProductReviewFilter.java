package moebox;

import java.io.IOException;
import javax.servlet.Filter;
import javax.servlet.FilterChain;
import javax.servlet.ServletException;
import javax.servlet.ServletRequest;
import javax.servlet.ServletResponse;
import javax.servlet.annotation.WebFilter;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebFilter("/community.jsp")
public class ProductReviewFilter implements Filter {
    @Override
    public void doFilter(ServletRequest incoming, ServletResponse outgoing, FilterChain chain)
            throws IOException, ServletException {
        HttpServletRequest request = (HttpServletRequest) incoming;
        HttpServletResponse response = (HttpServletResponse) outgoing;
        request.setCharacterEncoding("UTF-8");
        String id = request.getParameter("id");
        if (id != null && id.matches("[1-9][0-9]{0,9}")) {
            request.getRequestDispatcher("/WEB-INF/review-product.jsp").include(request, response);
            Object product = request.getAttribute("reviewProductId");
            if (product != null) {
                String target = ((Integer) product) > 0
                    ? "/product.jsp?id=" + product + "&tab=reviews#product-tabs" : "/new.jsp?view=all";
                response.setStatus(303);
                response.setHeader("Location", request.getContextPath() + target);
                return;
            }
        }
        if ("review".equals(request.getParameter("kind"))) {
            String product = request.getParameter("product");
            String target = product != null && product.matches("[1-9][0-9]{0,9}")
                ? "/product.jsp?id=" + product + "&tab=reviews#product-tabs" : "/new.jsp?view=all";
            response.setStatus(303);
            response.setHeader("Location", request.getContextPath() + target);
            return;
        }
        chain.doFilter(request, response);
    }
}
