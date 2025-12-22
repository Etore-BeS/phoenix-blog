defmodule BlogWeb.CommentController do
  use BlogWeb, :controller

  alias Blog.MyBlog
  alias Blog.MyBlog.Comment

  def create(conn, %{"comment" => comment_params, "article_id" => article_id} = _params) do

    case MyBlog.create_comment(Map.put(comment_params, "article_id", article_id)) do
      {:ok, _comment} ->
        conn
        |> put_flash(:info, "Comment created successfully")
        |> redirect(to: ~p"/articles/#{article_id}")

      {:error, %Ecto.Changeset{} = changeset} ->
        article = MyBlog.get_article!(article_id) |> Repo.preload(:comments)
        render(conn, "show.html", article: article, comment_changeset: changeset)
    end
  end

  def delete(conn, %{"article_id" => article_id, "id" => id}) do
    comment = MyBlog.get_comment_for_article!(article_id, id)
    {:ok, comment} = MyBlog.delete_comment(comment)

    conn
    |> put_flash(:info, "Comment deleted successfully")
    |> redirect(to: ~p"/articles/#{article_id}")
  end
end
