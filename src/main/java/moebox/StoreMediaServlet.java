package moebox;

import java.io.IOException;
import javax.servlet.ServletException;
import javax.servlet.annotation.MultipartConfig;
import javax.servlet.annotation.WebServlet;
import javax.servlet.http.HttpServlet;
import javax.servlet.http.HttpServletRequest;
import javax.servlet.http.HttpServletResponse;

@WebServlet("/store-media")
@MultipartConfig(maxFileSize = 4194304, maxRequestSize = 22020096, fileSizeThreshold = 0)
public class StoreMediaServlet extends HttpServlet {
    @Override
    protected void doGet(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        forward(request, response);
    }

    @Override
    protected void doPost(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.setCharacterEncoding("UTF-8");
        if (request.getSession(false) == null
                || request.getSession(false).getAttribute("userId") == null) {
            response.sendError(403);
            return;
        }
        try {
            request.setAttribute("storeMediaParts", request.getParts());
        } catch (IllegalStateException | ServletException invalidUpload) {
            response.sendError(413, "사진은 한 장당 4MB까지 업로드할 수 있어요.");
            return;
        }
        forward(request, response);
    }

    private void forward(HttpServletRequest request, HttpServletResponse response)
            throws ServletException, IOException {
        request.getRequestDispatcher("/WEB-INF/store-media.jsp").forward(request, response);
    }
}
